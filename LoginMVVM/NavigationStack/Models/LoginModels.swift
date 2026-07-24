//
//  LoginModels.swift
//  LoginMVVM
//
//  Created by sreekanth.garika on 24/07/26.
//

import Foundation

/// Raw user input for the login form.
struct LoginCredentials: Equatable {
    var email: String = ""
    var password: String = ""
}

/// Field-level validation errors. Conforms to `LocalizedError` so messages
/// can be surfaced directly in the UI and are easy to unit test.
enum FieldValidationError: LocalizedError, Equatable {
    case emailEmpty
    case emailInvalid
    case passwordEmpty
    case passwordTooShort(minLength: Int)

    var errorDescription: String? {
        switch self {
        case .emailEmpty:
            return "Email is required."
        case .emailInvalid:
            return "Enter a valid email address."
        case .passwordEmpty:
            return "Password is required."
        case .passwordTooShort(let minLength):
            return "Password must be at least \(minLength) characters."
        }
    }
}

/// Top level error surfaced by the ViewModel (network, auth failures, etc).
enum LoginFlowError: LocalizedError, Equatable {
    case invalidCredentials
    case network
    case unknown

    var errorDescription: String? {
        switch self {
        case .invalidCredentials:
            return "Incorrect email or password."
        case .network:
            return "Network error. Check your connection and try again."
        case .unknown:
            return "Something went wrong. Please try again."
        }
    }
}

/// Authenticated user returned on success.
struct AuthenticatedUser: Equatable, Hashable {
    let id: String
    let email: String
}
