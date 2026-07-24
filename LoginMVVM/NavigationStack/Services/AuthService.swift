//
//  AuthService.swift
//  LoginMVVM
//
//  Created by sreekanth.garika on 24/07/26.
//

import Foundation

/// Protocol boundary around authentication so the ViewModel never talks to
/// URLSession directly. This is what makes the ViewModel unit-testable.
protocol AuthServicing {
    func login(email: String, password: String) async throws -> AuthenticatedUser
}

/// Production implementation. Swap the URL / decoding for your real backend.
final class AuthService: AuthServicing {
    private let session: URLSession
    private let baseURL: URL

    init(session: URLSession = .shared,
         baseURL: URL = URL(string: "https://dummyjson.com/auth/login")!) {
        self.session = session
        self.baseURL = baseURL
    }

    struct LoginRequestBody: Encodable {
        let email: String
        let password: String
    }

    struct LoginResponseBody: Decodable {
        let id: String
        let email: String
    }

    func login(email: String, password: String) async throws -> AuthenticatedUser {
        var request = URLRequest(url: baseURL.appendingPathComponent("/login"))
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(
            LoginRequestBody(email: email, password: password)
        )

        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw LoginFlowError.network
        }

        guard let http = response as? HTTPURLResponse else {
            throw LoginFlowError.unknown
        }

        switch http.statusCode {
        case 200...299:
            let body = try JSONDecoder().decode(LoginResponseBody.self, from: data)
            return AuthenticatedUser(id: body.id, email: body.email)
        case 401, 403:
            throw LoginFlowError.invalidCredentials
        default:
            throw LoginFlowError.unknown
        }
    }
}

/// Lightweight in-memory mock, handy for SwiftUI previews and manual QA
/// builds. Unit tests use their own MockAuthService (see Tests/).
final class PreviewAuthService: AuthServicing {
    func login(email: String, password: String) async throws -> AuthenticatedUser {
        try await Task.sleep(nanoseconds: 500_000_000)
        guard password.count >= 8 else { throw LoginFlowError.invalidCredentials }
        return AuthenticatedUser(id: "preview-user", email: email)
    }
}
