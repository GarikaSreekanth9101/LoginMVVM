//
//  ErrorBanner.swift
//  LoginMVVM
//
//  Created by sreekanth.garika on 24/07/26.
//

import SwiftUI

/// Reusable banner for surfacing a top-level (non-field) error message,
/// e.g. network failures or invalid-credentials responses.
struct ErrorBanner: View {
    let message: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
            Text(message)
                .font(.subheadline)
            Spacer(minLength: 0)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color.red.opacity(0.15))
        )
        .foregroundStyle(.red)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isStaticText)
        // Ensures VoiceOver/Dynamic Type users are proactively notified
        // when an error appears, not just when they swipe onto it.
        .accessibilityLabel("Error: \(message)")
        .transition(.opacity.combined(with: .move(edge: .top)))
    }
}

#Preview {
    ErrorBanner(message: "Incorrect email or password.")
        .padding()
}

