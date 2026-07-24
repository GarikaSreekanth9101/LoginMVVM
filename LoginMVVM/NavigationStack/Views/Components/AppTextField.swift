//
//  AppTextField.swift
//  LoginMVVM
//
//  Created by sreekanth.garika on 24/07/26.
//

import SwiftUI

/// A reusable labeled text field with inline error text and full
/// accessibility support. Works for both plain text and secure fields.
struct AppTextField: View {
    let title: String
    @Binding var text: String
    var errorMessage: String?
    var isSecure: Bool = false
    var contentType: UITextContentType? = nil
    var keyboardType: UIKeyboardType = .default

    @FocusState private var isFocused: Bool
    @State private var isSecureVisible: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)

            HStack {
                Group {
                    if isSecure && !isSecureVisible {
                        SecureField("", text: $text)
                    } else {
                        TextField("", text: $text)
                    }
                }
                .focused($isFocused)
                .textContentType(contentType)
                .keyboardType(keyboardType)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)

                if isSecure {
                    Button {
                        isSecureVisible.toggle()
                    } label: {
                        Image(systemName: isSecureVisible ? "eye.slash" : "eye")
                            .foregroundStyle(.secondary)
                    }
                    .accessibilityLabel(isSecureVisible ? "Hide password" : "Show password")
                }
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color(uiColor: .secondarySystemBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(borderColor, lineWidth: isFocused ? 2 : 1)
            )

            if let errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(.red)
                    .accessibilityIdentifier("\(title)ErrorText")
            }
        }
        // Combine label + field + error into a single, coherent VoiceOver
        // announcement instead of forcing users to swipe through fragments.
        .accessibilityElement(children: .combine)
        .accessibilityLabel(title)
        .accessibilityValue(text.isEmpty ? "Empty" : (isSecure ? "Hidden" : text))
        .accessibilityHint(errorMessage ?? "")
    }

    private var borderColor: Color {
        if errorMessage != nil { return .red }
        return isFocused ? .accentColor : Color(uiColor: .separator)
    }
}

#Preview("Light") {
    AppTextFieldPreviewContainer()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    AppTextFieldPreviewContainer()
        .preferredColorScheme(.dark)
}

private struct AppTextFieldPreviewContainer: View {
    @State private var email = ""
    @State private var password = "short"
    var body: some View {
        VStack(spacing: 16) {
            AppTextField(title: "Email", text: $email, errorMessage: nil,
                         contentType: .emailAddress, keyboardType: .emailAddress)
            AppTextField(title: "Password", text: $password,
                         errorMessage: "Password must be at least 8 characters.",
                         isSecure: true, contentType: .password)
        }
        .padding()
    }
}
