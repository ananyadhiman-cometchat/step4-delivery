import Foundation
import CometChatUIKitSwift

final class AuthService {
    static let shared = AuthService()
    private init() {}

    private let tokenKey          = "del_auth_token"
    private let cometchatTokenKey = "del_cometchat_auth_token"
    private let userKey           = "del_current_user"

    var currentUser: User? {
        get {
            guard let data = UserDefaults.standard.data(forKey: userKey),
                  let user = try? JSONDecoder().decode(User.self, from: data) else { return nil }
            return user
        }
        set {
            if let user = newValue, let data = try? JSONEncoder().encode(user) {
                UserDefaults.standard.set(data, forKey: userKey)
            } else {
                UserDefaults.standard.removeObject(forKey: userKey)
            }
        }
    }

    var cometchatAuthToken: String? {
        UserDefaults.standard.string(forKey: cometchatTokenKey)
    }

    var isLoggedIn: Bool {
        UserDefaults.standard.string(forKey: tokenKey) != nil && currentUser != nil
    }

    func restoreSession() {
        if let token = UserDefaults.standard.string(forKey: tokenKey) {
            APIClient.shared.authToken = token
        }
    }

    func login(
        email: String,
        password: String,
        completion: @escaping (Result<AuthResponse, Error>) -> Void
    ) {
        APIClient.shared.login(email: email, password: password) { [weak self] result in
            switch result {
            case .success(let response):
                let tokenKey = self?.tokenKey ?? "del_auth_token"
                let ccKey    = self?.cometchatTokenKey ?? "del_cometchat_auth_token"
                UserDefaults.standard.set(response.token, forKey: tokenKey)
                UserDefaults.standard.set(response.cometchatAuthToken, forKey: ccKey)
                APIClient.shared.authToken = response.token
                self?.currentUser = response.user

                // Log into CometChat using the server-minted auth token (del- namespaced UIDs)
                CometChatUIKit.login(authToken: response.cometchatAuthToken) { ccResult in
                    switch ccResult {
                    case .success(let ccUser):
                        print("[CometChat] logged in as \(ccUser.uid ?? "")")
                    case .onError(let error):
                        print("[CometChat] login failed: \(error.errorDescription)")
                    @unknown default:
                        break
                    }
                }

                completion(.success(response))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }

    func logout() {
        // Best-effort CometChat logout (async, non-blocking)
        if let ccUser = CometChatUIKit.getLoggedInUser() {
            CometChatUIKit.logout(user: ccUser) { _ in }
        }

        UserDefaults.standard.removeObject(forKey: tokenKey)
        UserDefaults.standard.removeObject(forKey: cometchatTokenKey)
        UserDefaults.standard.removeObject(forKey: userKey)
        APIClient.shared.authToken = nil
    }
}
