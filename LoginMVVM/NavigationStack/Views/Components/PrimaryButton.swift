//
//  PrimaryButton.swift
//  LoginMVVM
//
//  Created by sreekanth.garika on 24/07/26.
//

import SwiftUI

/// A reusable full-width primary action button with a built-in loading
/// spinner state, used for submit actions across the app.
struct PrimaryButton: View {
    let title: String
    var isLoading: Bool = false
    var isEnabled: Bool = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Text(title)
                    .font(.headline)
                    .opacity(isLoading ? 0 : 1)

                if isLoading {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .tint(.white)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 48)
        }
        .buttonStyle(.borderedProminent)
        .disabled(!isEnabled || isLoading)
        .accessibilityLabel(title)
        .accessibilityAddTraits(.isButton)
        .accessibilityHint(isLoading ? "Loading" : "")
        // Announce loading transitions to VoiceOver users without
        // requiring them to re-focus the button.
        .accessibilityValue(isLoading ? "In progress" : "")
    }
}

#Preview {
    VStack(spacing: 16) {
        PrimaryButton(title: "Sign In", isLoading: false, isEnabled: true) {}
        PrimaryButton(title: "Sign In", isLoading: true, isEnabled: true) {}
        PrimaryButton(title: "Sign In", isLoading: false, isEnabled: false) {}
    }
    .padding()
}

