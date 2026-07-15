import Foundation

final class APIClient {
    static let shared = APIClient()

    private let session: URLSession
    private(set) var baseURL: String

    private init() {
        let env = ProcessInfo.processInfo.environment["API_URL"] ?? "http://localhost:8080"
        baseURL = env.hasSuffix("/") ? String(env.dropLast()) : env
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        session = URLSession(configuration: config)
    }

    var authToken: String? {
        get { UserDefaults.standard.string(forKey: "del_auth_token") }
        set { UserDefaults.standard.set(newValue, forKey: "del_auth_token") }
    }

    // MARK: - Core request

    func request<T: Decodable>(
        method: String,
        path: String,
        body: Encodable? = nil,
        completion: @escaping (Result<T, Error>) -> Void
    ) {
        guard let url = URL(string: baseURL + path) else {
            DispatchQueue.main.async {
                completion(.failure(AppError.invalidURL))
            }
            return
        }

        var req = URLRequest(url: url)
        req.httpMethod = method
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")

        if let token = authToken {
            req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        if let body = body {
            req.httpBody = try? JSONEncoder().encode(body)
        }

        session.dataTask(with: req) { data, response, error in
            if let error = error {
                DispatchQueue.main.async { completion(.failure(error)) }
                return
            }

            guard let data = data else {
                DispatchQueue.main.async { completion(.failure(AppError.noData)) }
                return
            }

            let decoder = JSONDecoder()

            if let http = response as? HTTPURLResponse, http.statusCode >= 400 {
                let message = (try? decoder.decode(APIError.self, from: data))?.detail ?? "HTTP \(http.statusCode)"
                DispatchQueue.main.async {
                    completion(.failure(AppError.server(message)))
                }
                return
            }

            do {
                let result = try decoder.decode(T.self, from: data)
                DispatchQueue.main.async { completion(.success(result)) }
            } catch {
                DispatchQueue.main.async { completion(.failure(error)) }
            }
        }.resume()
    }

    // MARK: - Auth

    func login(email: String, password: String, completion: @escaping (Result<AuthResponse, Error>) -> Void) {
        request(method: "POST", path: "/api/auth/login", body: LoginRequest(email: email, password: password), completion: completion)
    }

    // MARK: - Parcels

    func getParcels(
        page: Int = 1,
        limit: Int = 20,
        status: String? = nil,
        courierUid: String? = nil,
        customerUid: String? = nil,
        completion: @escaping (Result<PaginatedResponse<Parcel>, Error>) -> Void
    ) {
        var query = "?page=\(page)&limit=\(limit)"
        if let s = status { query += "&status=\(s)" }
        if let c = courierUid { query += "&courier_uid=\(c)" }
        if let cu = customerUid { query += "&customer_uid=\(cu)" }
        request(method: "GET", path: "/api/parcels\(query)", completion: completion)
    }

    func getParcel(id: String, completion: @escaping (Result<Parcel, Error>) -> Void) {
        request(method: "GET", path: "/api/parcels/\(id)", completion: completion)
    }

    func patchParcel(id: String, update: ParcelUpdateRequest, completion: @escaping (Result<Parcel, Error>) -> Void) {
        request(method: "PATCH", path: "/api/parcels/\(id)", body: update, completion: completion)
    }

    func getParcelEvents(parcelId: String, completion: @escaping (Result<PaginatedResponse<ParcelEvent>, Error>) -> Void) {
        request(method: "GET", path: "/api/parcels/\(parcelId)/events?page=1&limit=50", completion: completion)
    }

    // MARK: - Routes

    func getRoutes(
        courierUid: String? = nil,
        completion: @escaping (Result<PaginatedResponse<Route>, Error>) -> Void
    ) {
        var query = "?page=1&limit=20"
        if let c = courierUid { query += "&courier_uid=\(c)" }
        request(method: "GET", path: "/api/routes\(query)", completion: completion)
    }

    func getRoute(id: String, completion: @escaping (Result<Route, Error>) -> Void) {
        request(method: "GET", path: "/api/routes/\(id)", completion: completion)
    }

    // MARK: - Users

    func getUsers(completion: @escaping (Result<PaginatedResponse<User>, Error>) -> Void) {
        request(method: "GET", path: "/api/users?page=1&limit=100", completion: completion)
    }
}

// MARK: - Error types

enum AppError: LocalizedError {
    case invalidURL
    case noData
    case server(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid URL"
        case .noData: return "No data received"
        case .server(let msg): return msg
        }
    }
}
