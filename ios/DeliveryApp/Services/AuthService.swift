import Foundation

final class AuthService {
    static let shared = AuthService()
    private init() {}

    private let tokenKey = "del_auth_token"
    private let cometchatTokenKey = "del_cometchat_auth_token"
    private let userKey = "del_current_user"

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
                UserDefaults.standard.set(response.token, forKey: self?.tokenKey ?? "del_auth_token")
                UserDefaults.standard.set(response.cometchatAuthToken, forKey: self?.cometchatTokenKey ?? "del_cometchat_auth_token")
                APIClient.shared.authToken = response.token
                self?.currentUser = response.user
                completion(.success(response))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }

    func logout() {
        UserDefaults.standard.removeObject(forKey: tokenKey)
        UserDefaults.standard.removeObject(forKey: cometchatTokenKey)
        UserDefaults.standard.removeObject(forKey: userKey)
        APIClient.shared.authToken = nil
    }
}
