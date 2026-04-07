//
//  DexcomService.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Foundation
import AuthenticationServices
import os

@MainActor
@Observable
final class DexcomService: DexcomServiceProtocol {
    private let logger = Logger(subsystem: AppInfo.bundleIdentifier, category: "Dexcom")

    var isConnected = false
    var isLoading = false
    var lastError: String?

    private let baseURL: String
    private let session: URLSession
    private var isRefreshing = false

    private static let jsonDecoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            let string = try container.decode(String.self)
            // Try fractional seconds first, then standard ISO8601
            let formatters: [ISO8601DateFormatter] = {
                let withFractional = ISO8601DateFormatter()
                withFractional.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
                let standard = ISO8601DateFormatter()
                standard.formatOptions = [.withInternetDateTime]
                return [withFractional, standard]
            }()
            for formatter in formatters {
                if let date = formatter.date(from: string) {
                    return date
                }
            }
            throw DecodingError.dataCorruptedError(
                in: container, debugDescription: "Invalid date: \(string)"
            )
        }
        return decoder
    }()

    init(useSandbox: Bool = false, session: URLSession? = nil) {
        self.baseURL = useSandbox
            ? AppInfo.DexcomAPI.sandboxBaseURL
            : AppInfo.DexcomAPI.productionBaseURL
        if let session {
            self.session = session
        } else {
            let config = URLSessionConfiguration.default
            config.timeoutIntervalForRequest = NetworkTimeout.apiCall
            config.timeoutIntervalForResource = NetworkTimeout.resource
            self.session = URLSession(configuration: config)
        }
        self.isConnected = KeychainService.loadString(.dexcomAccessToken) != nil
    }

    /// Centralized timeout configuration for network requests.
    enum NetworkTimeout {
        static let apiCall: TimeInterval = 15
        static let authFlow: TimeInterval = 30
        static let tokenRefresh: TimeInterval = 10
        static let resource: TimeInterval = 60
    }

    // MARK: - OAuth

    func authenticate() async throws {
        isLoading = true
        defer { isLoading = false }

        let authURL = buildAuthURL()
        let callbackURL = try await performWebAuth(url: authURL)
        let code = try extractAuthCode(from: callbackURL)
        try await exchangeCodeForToken(code: code)
        isConnected = true
        UserDefaults.standard.set(true, forKey: AppInfo.UserDefaultsKey.dexcomConnected)
        logger.info("Dexcom authentication successful")
    }

    func disconnect() {
        KeychainService.deleteAll()
        isConnected = false
        UserDefaults.standard.set(false, forKey: AppInfo.UserDefaultsKey.dexcomConnected)
        logger.info("Dexcom disconnected")
    }

    // MARK: - API Calls

    func fetchEGVs(startDate: Date, endDate: Date) async throws -> [GlucoseReading] {
        let params = dateQueryParams(start: startDate, end: endDate)
        let response: DexcomEGVResponse = try await withRetry(
            shouldRetry: isDexcomRetryable
        ) { [self] in
            try await request(path: "/v3/users/self/egvs", queryParams: params)
        }
        return response.records
    }

    func fetchEvents(startDate: Date, endDate: Date) async throws -> [GlucoseEvent] {
        let params = dateQueryParams(start: startDate, end: endDate)
        let response: DexcomEventsResponse = try await withRetry(
            shouldRetry: isDexcomRetryable
        ) { [self] in
            try await request(path: "/v3/users/self/events", queryParams: params)
        }
        return response.records
    }

    func fetchDataRange() async throws -> DexcomDataRange {
        try await withRetry(shouldRetry: isDexcomRetryable) { [self] in
            try await request(path: "/v3/users/self/dataRange", queryParams: [:])
        }
    }

    // MARK: - Private: Network

    private func request<T: Decodable>(path: String, queryParams: [String: String]) async throws -> T {
        guard var components = URLComponents(string: baseURL + path) else {
            throw DexcomError.invalidURL
        }
        if !queryParams.isEmpty {
            components.queryItems = queryParams.map { URLQueryItem(name: $0.key, value: $0.value) }
        }
        guard let url = components.url else { throw DexcomError.invalidURL }

        var urlRequest = URLRequest(url: url)
        urlRequest.setValue("application/json", forHTTPHeaderField: "Accept")

        guard let token = KeychainService.loadString(.dexcomAccessToken) else {
            throw DexcomError.notAuthenticated
        }
        urlRequest.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")

        let (data, response) = try await session.data(for: urlRequest)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw DexcomError.invalidResponse
        }

        if httpResponse.statusCode == 401 && !isRefreshing {
            try await refreshToken()
            return try await request(path: path, queryParams: queryParams)
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            if httpResponse.statusCode == 429 {
                throw DexcomError.rateLimited
            }
            throw DexcomError.httpError(httpResponse.statusCode)
        }

        return try Self.jsonDecoder.decode(T.self, from: data)
    }

    // MARK: - Private: OAuth Helpers

    private func buildAuthURL() -> URL {
        var components = URLComponents(string: baseURL + AppInfo.DexcomAPI.loginPath)!
        components.queryItems = [
            URLQueryItem(name: "client_id", value: AppInfo.DexcomAPI.clientID),
            URLQueryItem(name: "redirect_uri", value: AppInfo.DexcomAPI.redirectURI),
            URLQueryItem(name: "response_type", value: "code"),
            URLQueryItem(name: "scope", value: AppInfo.DexcomAPI.scope),
        ]
        return components.url!
    }

    @MainActor
    private func performWebAuth(url: URL) async throws -> URL {
        try await withCheckedThrowingContinuation { continuation in
            let authSession = ASWebAuthenticationSession(
                url: url,
                callbackURLScheme: "fastingtimer"
            ) { callbackURL, error in
                if let error {
                    continuation.resume(throwing: DexcomError.authFailed(error.localizedDescription))
                } else if let callbackURL {
                    continuation.resume(returning: callbackURL)
                } else {
                    continuation.resume(throwing: DexcomError.authFailed("No callback URL"))
                }
            }
            authSession.prefersEphemeralWebBrowserSession = false
            authSession.start()
        }
    }

    private func extractAuthCode(from url: URL) throws -> String {
        guard let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
              let code = components.queryItems?.first(where: { $0.name == "code" })?.value else {
            throw DexcomError.authFailed("No authorization code in callback")
        }
        return code
    }

    private func exchangeCodeForToken(code: String) async throws {
        let url = URL(string: baseURL + AppInfo.DexcomAPI.tokenPath)!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")

        let body: [String: String] = [
            "client_id": AppInfo.DexcomAPI.clientID,
            "client_secret": AppInfo.DexcomAPI.clientSecret,
            "code": code,
            "grant_type": "authorization_code",
            "redirect_uri": AppInfo.DexcomAPI.redirectURI,
        ]
        request.httpBody = body.map { "\($0.key)=\($0.value)" }
            .joined(separator: "&")
            .data(using: .utf8)

        let (data, _) = try await session.data(for: request)
        try saveTokenResponse(data)
    }

    private func refreshToken() async throws {
        guard let refreshToken = KeychainService.loadString(.dexcomRefreshToken) else {
            throw DexcomError.notAuthenticated
        }

        isRefreshing = true
        defer { isRefreshing = false }

        let url = URL(string: baseURL + AppInfo.DexcomAPI.tokenPath)!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")

        let body: [String: String] = [
            "client_id": AppInfo.DexcomAPI.clientID,
            "client_secret": AppInfo.DexcomAPI.clientSecret,
            "refresh_token": refreshToken,
            "grant_type": "refresh_token",
            "redirect_uri": AppInfo.DexcomAPI.redirectURI,
        ]
        request.httpBody = body.map { "\($0.key)=\($0.value)" }
            .joined(separator: "&")
            .data(using: .utf8)

        let (data, _) = try await session.data(for: request)
        try saveTokenResponse(data)
        logger.info("Token refreshed successfully")
    }

    private func saveTokenResponse(_ data: Data) throws {
        struct TokenResponse: Codable {
            let access_token: String
            let refresh_token: String
            let expires_in: Int
        }
        let token = try JSONDecoder().decode(TokenResponse.self, from: data)
        KeychainService.save(token.access_token, for: .dexcomAccessToken)
        KeychainService.save(token.refresh_token, for: .dexcomRefreshToken)
        let expiration = Date().addingTimeInterval(TimeInterval(token.expires_in))
        KeychainService.save(expiration.ISO8601Format(), for: .dexcomTokenExpiration)
    }

    // MARK: - Helpers

    private func dateQueryParams(start: Date, end: Date) -> [String: String] {
        let formatter = ISO8601DateFormatter()
        return [
            "startDate": formatter.string(from: start),
            "endDate": formatter.string(from: end),
        ]
    }
}

enum DexcomError: LocalizedError {
    case invalidURL
    case notAuthenticated
    case invalidResponse
    case httpError(Int)
    case rateLimited
    case authFailed(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid Dexcom API URL"
        case .notAuthenticated: return "Not connected to Dexcom"
        case .invalidResponse: return "Invalid response from Dexcom"
        case .httpError(let code): return "Dexcom API error: HTTP \(code)"
        case .rateLimited: return "Too many requests. Please try again later."
        case .authFailed(let reason): return "Authentication failed: \(reason)"
        }
    }
}
