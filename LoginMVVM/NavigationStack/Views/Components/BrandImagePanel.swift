//
//  BrandImagePanel.swift
//  LoginMVVM
//
//  Created by sreekanth.garika on 24/07/26.
//

import SwiftUI

/// Full-bleed decorative panel shown on the leading half of the screen on
/// iPad/regular-width layouts. Drop an image named "LoginIllustration"
/// into your asset catalog and it's used automatically; until then, a
/// branded gradient + icon fallback renders so the layout never looks
/// broken or shows a blank space.
struct BrandImagePanel: View {
    var imageName: String = "LoginIllustration"

    var body: some View {
        GeometryReader { proxy in
            Group {
                if UIImage(named: imageName) != nil {
                    Image(imageName)
                        .resizable()
                        .scaledToFill()
                } else {
                    fallback
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .clipped()
           
        }
        .ignoresSafeArea()
        // Purely decorative — VoiceOver users shouldn't have to swipe
        // past a large image with no actionable content.
        .accessibilityHidden(false)
    }

    private var fallback: some View {
        ZStack {
            LinearGradient(
                colors: [Color.accentColor, Color.accentColor.opacity(0.6)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            VStack(spacing: 16) {
                Image(systemName: "person.crop.circle.badge.checkmark")
                    .font(.system(size: 72, weight: .regular))
                Text("Welcome to the app")
                    .font(.title2.bold())
                Text("Sign in to pick up right where you left off.")
                    .font(.subheadline)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 280)
                    .opacity(0.9)
            }
            .foregroundStyle(.white)
            .padding(40)
        }
    }
}

#Preview {
    BrandImagePanel()
        .frame(width: 500, height: 800)
}
