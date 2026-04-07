//
//  String+.swift
//  FastingTimer
//
//  Copyright (c) 2026 Andygile. All rights reserved.
//

import Foundation

extension String {
    func localized(comment: String = "") -> String {
        NSLocalizedString(self, comment: comment)
    }

    func localized(with argument: CVarArg, comment: String = "") -> String {
        String(format: self.localized(comment: comment), argument)
    }
}
