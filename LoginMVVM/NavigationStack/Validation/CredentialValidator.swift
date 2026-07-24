//
//  CredentialValidator.swift
//  LoginMVVM
//
//  Created by sreekanth.garika on 24/07/26.
//

import Foundation

/// Abstraction over validation so the ViewModel can be tested against a
/// fake validator, and rules can change without touching the ViewModel.
protocol CredentialValidating {
    func validateEmail(_ email: String) -> FieldValidationError?
    func validatePassword(_ password: String) -> FieldValidationError?
}

/// Default production validator. Pure functions -> trivially unit-testable.
struct CredentialValidator: CredentialValidating {
    let minimumPasswordLength: Int

    init(minimumPasswordLength: Int = 8) {
        self.minimumPasswordLength = minimumPasswordLength
    }

    private static let emailRegex =
        #"^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"#

    func validateEmail(_ email: String) -> FieldValidationError? {
        let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return .emailEmpty }
        let predicate = NSPredicate(format: "SELF MATCHES %@", Self.emailRegex)
        return predicate.evaluate(with: trimmed) ? nil : .emailInvalid
    }

    func validatePassword(_ password: String) -> FieldValidationError? {
        if password.isEmpty { return .passwordEmpty }
        if password.count < minimumPasswordLength {
            return .passwordTooShort(minLength: minimumPasswordLength)
        }
        return nil
    }
}

