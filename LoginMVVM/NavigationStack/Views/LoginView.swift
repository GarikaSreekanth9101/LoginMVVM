//
//  LoginView.swift
//  LoginMVVM
//
//  Created by sreekanth.garika on 24/07/26.
//

import SwiftUI

struct LoginView: View {
    @StateObject var viewModel: LoginViewModel
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @AccessibilityFocusState private var bannerFocused: Bool

    /// Regular width covers iPad (both orientations) and large iPhones in
    /// landscape. Compact width covers iPhone portrait and small iPhones
    /// in landscape, as well as iPad Split View / Slide Over at narrow
    /// widths — checking size class (not device idiom) handles all of
    /// these correctly for free.
    private var isRegularWidth: Bool {
        horizontalSizeClass == .regular
    }

    var body: some View {
        Group {
            if isRegularWidth {
                splitLayout
            } else {
                compactLayout
            }
        }
        .background(Color(uiColor: .systemBackground))
        .scrollDismissesKeyboard(.interactively)
        .navigationTitle("Sign In")
        .navigationBarTitleDisplayMode(.inline)
        // On iPad the image panel runs edge-to-edge under the status bar;
        // hide the bar's background so it doesn't cut a visible line
        // across the image. iPhone keeps the normal bar chrome.
        .toolbarBackground(isRegularWidth ? .hidden : .automatic, for: .navigationBar)
    }

    // MARK: - iPad / regular width: image left, form right, vertically centered

    private var splitLayout: some View {
        GeometryReader { outerProxy in
            HStack(spacing: 0) {
                BrandImagePanel()
                    .frame(width: outerProxy.size.width * 0.5, height: outerProxy.size.height)
                    .clipped()

                GeometryReader { proxy in
                    ScrollView {
                        VStack(spacing: 0) {
                            Spacer(minLength: 24)
                            formContent
                                .frame(maxWidth: 400)
                                .frame(maxWidth: .infinity) // center the 400pt column
                                .padding(.horizontal, 32)
                            Spacer(minLength: 24)
                        }
                        .frame(maxWidth: .infinity, minHeight: proxy.size.height)
                    }
                }
                .frame(width: outerProxy.size.width * 0.5, height: outerProxy.size.height)
            }
        }
        .ignoresSafeArea()
    }

    // MARK: - iPhone / compact width: simple stacked, scrollable form

    private var compactLayout: some View {
        ScrollView {
            formContent
                .padding(24)
        }
    }

    /// The actual form fields — identical on every device. Only the
    /// surrounding container (split vs. stacked, width, centering) adapts.
    private var formContent: some View {
        VStack(alignment: .leading, spacing: 20) {
            header

            if let bannerError = viewModel.bannerError {
                ErrorBanner(message: bannerError.localizedDescription)
                    .accessibilityFocused($bannerFocused)
                    .onAppear { bannerFocused = true }
            }

            emailField
            passwordField

            Button("Forgot password?") {
                viewModel.forgotPasswordTapped()
            }
            .font(.footnote.weight(.medium))
            .accessibilityHint("Opens the password reset screen")

            PrimaryButton(
                title: "Sign In",
                isLoading: viewModel.isLoading,
                isEnabled: viewModel.isSubmitEnabled
            ) {
                Task { await viewModel.submit() }
            }
            .padding(.top, 8)
        }
    }

    private var emailField: some View {
        AppTextField(
            title: "Email",
            text: $viewModel.email,
            errorMessage: viewModel.emailError?.errorDescription,
            isSecure: false,
            contentType: .emailAddress,
            keyboardType: .emailAddress
        )
    }

    private var passwordField: some View {
        AppTextField(
            title: "Password",
            text: $viewModel.password,
            errorMessage: viewModel.passwordError?.errorDescription,
            isSecure: true,
            contentType: .password
        )
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Welcome back")
                .font(.largeTitle.bold())
            Text("Sign in to continue")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

// MARK: - Placeholder destinations for the coordinator to push to.

struct HomeView: View {
    let user: AuthenticatedUser
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .font(.largeTitle)
                .foregroundStyle(.green)
            Text("Signed in as \(user.email)")
        }
        .navigationTitle("Home")
    }
}

struct ForgotPasswordView: View {
    var body: some View {
        Text("Password reset flow goes here.")
            .navigationTitle("Forgot Password")
    }
}

// MARK: - Previews

private func makeLoginView() -> some View {
    NavigationStack {
        LoginView(viewModel: LoginViewModel(
            authService: PreviewAuthService(),
            validator: CredentialValidator(),
            coordinator: nil
        ))
    }
}

#Preview("iPhone – Light") {
    makeLoginView()
        .preferredColorScheme(.light)
}

#Preview("iPhone – Dark") {
    makeLoginView()
        .preferredColorScheme(.dark)
}

#Preview("iPhone – Landscape") {
    makeLoginView()
        .previewInterfaceOrientation(.landscapeLeft)
}

#Preview("iPad – Portrait") {
    makeLoginView()
        .previewDevice(PreviewDevice(rawValue: "iPad Pro (11-inch) (4th generation)"))
        .previewInterfaceOrientation(.portrait)
}

#Preview("iPad – Landscape") {
    makeLoginView()
        .previewDevice(PreviewDevice(rawValue: "iPad Pro (11-inch) (4th generation)"))
        .previewInterfaceOrientation(.landscapeLeft)
}

#Preview("iPad – Split View (Compact width)") {
    // Simulates iPad multitasking at ~1/3 screen, which reports a compact
    // horizontal size class just like iPhone portrait.
    makeLoginView()
        .frame(width: 375)
}
