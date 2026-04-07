//
//  KeychainService.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Foundation
import os

/// Generic Keychain CRUD for OAuth token storage.
enum KeychainService {
    private static let logger = Logger(subsystem: AppInfo.bundleIdentifier, category: "Keychain")

    enum Key: String, CaseIterable {
        case dexcomAccessToken = "com.andygile.fastingtimer.dexcom.accessToken"
        case dexcomRefreshToken = "com.andygile.fastingtimer.dexcom.refreshToken"
        case dexcomTokenExpiration = "com.andygile.fastingtimer.dexcom.tokenExpiration"
    }

    @discardableResult
    static func save(_ data: Data, for key: Key) -> Bool {
        delete(key)
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key.rawValue,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlock
        ]
        let status = SecItemAdd(query as CFDictionary, nil)
        if status != errSecSuccess {
            logger.error("Keychain save failed for \(key.rawValue): \(status)")
        }
        return status == errSecSuccess
    }

    @discardableResult
    static func save(_ string: String, for key: Key) -> Bool {
        guard let data = string.data(using: .utf8) else { return false }
        return save(data, for: key)
    }

    static func load(_ key: Key) -> Data? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key.rawValue,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess else { return nil }
        return result as? Data
    }

    static func loadString(_ key: Key) -> String? {
        guard let data = load(key) else { return nil }
        return String(data: data, encoding: .utf8)
    }

    @discardableResult
    static func delete(_ key: Key) -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key.rawValue
        ]
        let status = SecItemDelete(query as CFDictionary)
        return status == errSecSuccess || status == errSecItemNotFound
    }

    static func deleteAll() {
        for key in Key.allCases {
            delete(key)
        }
    }
}
