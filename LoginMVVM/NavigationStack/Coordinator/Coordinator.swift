//
//  Coordinator.swift
//  LoginMVVM
//
//  Created by sreekanth.garika on 24/07/26.
//

import SwiftUI

/// All destinations reachable from the auth flow. Keeping routes as an enum
/// (rather than pushing Views directly) keeps navigation logic testable and
/// out of the Views entirely.
enum AppRoute: Hashable {
    case login
    case home(user: AuthenticatedUser)
    case forgotPassword
}

// AuthenticatedUser needs to be Hashable for AppRoute to be Hashable.
//extension AuthenticatedUser: Hashable {}

/// Coordinator protocol so any concrete coordinator (or a mock in tests)
/// can drive navigation without the View owning a NavigationStack directly.
@MainActor
protocol Coordinator: AnyObject {
    var path: NavigationPath { get set }
    func push(_ route: AppRoute)
    func pop()
    func popToRoot()
}

/// Concrete, observable coordinator used by the real app. Holds the
/// NavigationStack's path and is injected into Views/ViewModels that need
/// to trigger navigation (e.g. LoginViewModel navigating to Home on success).
@MainActor
final class AppCoordinator: ObservableObject, Coordinator {
    @Published var path = NavigationPath()

    func push(_ route: AppRoute) {
        path.append(route)
    }

    func pop() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }

    func popToRoot() {
        path.removeLast(path.count)
    }

    /// Builds the destination view for a given route. Centralizing this
    /// keeps the root App/RootView free of a giant switch statement.
    @ViewBuilder
    func view(for route: AppRoute) -> some View {
        switch route {
        case .login:
            LoginView(viewModel: LoginViewModel(
                authService: AuthService(),
                validator: CredentialValidator(),
                coordinator: self
            ))
        case .home(let user):
            HomeView(user: user)
        case .forgotPassword:
            ForgotPasswordView()
        }
    }
}

