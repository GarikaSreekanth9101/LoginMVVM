# LoginMVVM

A SwiftUI login screen built with MVVM, async/await, a navigation
coordinator, and a fully unit-testable architecture.

## Structure

```
LoginMVVM/
├── App/
│   └── LoginMVVMApp.swift          // @main, wires AppCoordinator to NavigationStack
├── Models/
│   └── LoginModels.swift           // LoginCredentials, FieldValidationError, LoginFlowError, AuthenticatedUser
├── Validation/
│   └── CredentialValidator.swift   // CredentialValidating protocol + default implementation
├── Services/
│   └── AuthService.swift           // AuthServicing protocol, live + preview implementations
├── Coordinator/
│   └── Coordinator.swift           // AppRoute enum, Coordinator protocol, AppCoordinator
├── ViewModels/
│   └── LoginViewModel.swift        // @MainActor ObservableObject, async submit()
├── Views/
│   ├── LoginView.swift             // Screen + HomeView/ForgotPasswordView placeholders
│   └── Components/
│       ├── AppTextField.swift      // Reusable accessible text field
│       ├── PrimaryButton.swift     // Reusable loading-aware button
│       └── ErrorBanner.swift       // Reusable error banner
└── Tests/
    └── LoginViewModelTests.swift   // ViewModel + validator unit tests (XCTest)
```

## Why it's testable

Every dependency the ViewModel needs is a **protocol**:
`AuthServicing`, `CredentialValidating`, `Coordinator`. Tests inject mocks
for all three, so `LoginViewModelTests` runs fully offline and in
milliseconds — no networking, no UIKit, no real navigation stack.

## Setting it up in Xcode

1. Create a new iOS App project (SwiftUI lifecycle), name it `LoginMVVM`.
2. Drag the `App`, `Models`, `Validation`, `Services`, `Coordinator`,
   `ViewModels`, and `Views` folders into the app target.
3. Add a Unit Test target if one doesn't exist (File → New → Target →
   Unit Testing Bundle), then drag `Tests/LoginViewModelTests.swift`
   into that target instead of the app target.
4. In the test target's build settings, make sure "Testable" is enabled
   for the app target, and add `@testable import LoginMVVM` (already in
   the test file) — this requires the test target to depend on the app
   target.
5. Build & run. ⌘U runs the test suite.

## Extending it

- **Real backend:** point `AuthService.baseURL` at your API and adjust
  `LoginRequestBody`/`LoginResponseBody` to match your contract.
- **More screens:** add cases to `AppRoute`, handle them in
  `AppCoordinator.view(for:)`, and push via `coordinator.push(.yourRoute)`.
- **Biometric/social login, remember-me, etc.:** add methods to
  `AuthServicing` and corresponding ViewModel state — the existing test
  pattern (mock the protocol, assert ViewModel state) extends directly.

## Accessibility & Dark Mode notes

- All colors use semantic system colors (`.systemBackground`,
  `.secondarySystemBackground`, `.secondary`, `.accentColor`) so Dark
  Mode support is automatic — no manual color branching.
- `AppTextField` combines label/value/error into one VoiceOver-readable
  element and exposes a show/hide toggle for passwords with its own
  accessibility label.
- `ErrorBanner` uses `.accessibilityFocused` in `LoginView` so VoiceOver
  users are moved to the error the moment it appears, instead of having
  to discover it by swiping.
- `PrimaryButton` reports its loading state via `accessibilityValue` so
  VoiceOver announces "In progress" during the async call.
