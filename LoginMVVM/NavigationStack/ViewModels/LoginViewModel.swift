//
//  LoginViewModel.swift
//  LoginMVVM
//
//  Created by sreekanth.garika on 24/07/26.
//

import Foundation

/// Drives the LoginView. Depends only on protocols (`AuthServicing`,
/// `CredentialValidating`, `Coordinator`) so it can be unit tested with
/// fakes/mocks and has zero knowledge of SwiftUI Views.
@MainActor
final class LoginViewModel: ObservableObject {

    // MARK: Published state consumed by the View

    @Published var email: String = "" {
        didSet { emailError = nil } // clear stale error as user edits
    }
    @Published var password: String = "" {
        didSet { passwordError = nil }
    }
    @Published private(set) var emailError: FieldValidationError?
    @Published private(set) var passwordError: FieldValidationError?
    @Published private(set) var isLoading: Bool = false
    @Published var bannerError: LoginFlowError?

    /// Drives disabling the submit button; recomputed from current input.
    var isSubmitEnabled: Bool {
        !email.isEmpty && !password.isEmpty && !isLoading
    }

    // MARK: Dependencies (all protocols -> injectable fakes in tests)

    private let authService: AuthServicing
    private let validator: CredentialValidating
    private weak var coordinator: Coordinator?

    init(authService: AuthServicing,
         validator: CredentialValidating,
         coordinator: Coordinator?) {
        self.authService = authService
        self.validator = validator
        self.coordinator = coordinator
    }

    /// Runs local validation. Returns true if the form is valid.
    /// Exposed separately from `submit()` so tests can assert validation
    /// behavior without touching the network layer.
    @discardableResult
    func validate() -> Bool {
        emailError = validator.validateEmail(email)
        passwordError = validator.validatePassword(password)
        return emailError == nil && passwordError == nil
    }

    /// Full submit flow: validate -> call service -> navigate or surface error.
    func submit() async {
        bannerError = nil
        guard validate() else { return }

        isLoading = true
        defer { isLoading = false }

        do {
            let user = try await authService.login(email: email, password: password)
            coordinator?.push(.home(user: user))
        } catch let error as LoginFlowError {
            bannerError = error
        } catch {
            bannerError = .unknown
        }
    }

    func forgotPasswordTapped() {
        coordinator?.push(.forgotPassword)
    }
}
