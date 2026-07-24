//
//  LoginMVVMApp.swift
//  LoginMVVM
//
//  Created by sreekanth.garika on 24/07/26.
//

import SwiftUI

@main
struct LoginMVVMApp: App {
    @StateObject private var coordinator = AppCoordinator()

    var body: some Scene {
        WindowGroup {
            NavigationStack(path: $coordinator.path) {
                coordinator.view(for: .login)
                    .navigationDestination(for: AppRoute.self) { route in
                        coordinator.view(for: route)
                    }
            }
            // Also honors system Dark Mode by default (no forced override).
            .environmentObject(coordinator)
        }
    }
}
