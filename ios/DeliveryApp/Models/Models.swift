import Foundation

// MARK: - Auth

struct LoginRequest: Encodable {
    let email: String
    let password: String
}

struct AuthResponse: Decodable {
    let token: String
    let cometchatAuthToken: String
    let user: User

    enum CodingKeys: String, CodingKey {
        case token
        case cometchatAuthToken = "cometchat_auth_token"
        case user
    }
}

// MARK: - User

struct User: Codable {
    let uid: String
    let name: String
    let email: String
    let role: String
    let avatarUrl: String?
    let phone: String?
    let status: String?

    enum CodingKeys: String, CodingKey {
        case uid, name, email, role, phone, status
        case avatarUrl = "avatar_url"
    }

    var userRole: UserRole { UserRole(rawValue: role) ?? .customer }
}

// MARK: - Parcel

struct Parcel: Decodable {
    let id: String
    let trackingNumber: String
    let customerUid: String
    let courierUid: String?
    let dispatcherUid: String?
    let status: String
    let description: String
    let declaredValue: String
    let pickupAddress: String
    let deliveryAddress: String
    let estimatedDelivery: String
    let deliveredAt: String?
    let createdAt: String
    let customerName: String?   // resolved by the API's users join
    let courierName: String?
    let dispatcherName: String?

    enum CodingKeys: String, CodingKey {
        case id, status, description
        case trackingNumber = "tracking_number"
        case customerUid = "customer_uid"
        case courierUid = "courier_uid"
        case dispatcherUid = "dispatcher_uid"
        case declaredValue = "declared_value"
        case pickupAddress = "pickup_address"
        case deliveryAddress = "delivery_address"
        case estimatedDelivery = "estimated_delivery"
        case deliveredAt = "delivered_at"
        case createdAt = "created_at"
        case customerName = "customer_name"
        case courierName = "courier_name"
        case dispatcherName = "dispatcher_name"
    }

    var parcelStatus: ParcelStatus { ParcelStatus(rawValue: status) ?? .pending }
}

struct ParcelUpdateRequest: Encodable {
    var status: String?
    var courierUid: String?
    var note: String?

    enum CodingKeys: String, CodingKey {
        case status, note
        case courierUid = "courier_uid"
    }
}

// MARK: - Parcel Event

struct ParcelEvent: Decodable {
    let id: String
    let parcelId: String
    let actorUid: String
    let eventType: String
    let note: String?
    let occurredAt: String

    enum CodingKeys: String, CodingKey {
        case id, note
        case parcelId = "parcel_id"
        case actorUid = "actor_uid"
        case eventType = "event_type"
        case occurredAt = "occurred_at"
    }
}

// MARK: - Route

struct Route: Decodable {
    let id: String
    let courierUid: String
    let date: String
    let parcelIds: [String]
    let status: String
    let createdByUid: String
    let createdAt: String

    enum CodingKeys: String, CodingKey {
        case id, date, status
        case courierUid = "courier_uid"
        case parcelIds = "parcel_ids"
        case createdByUid = "created_by_uid"
        case createdAt = "created_at"
    }
}

// MARK: - Pagination

struct Pagination: Decodable {
    let page: Int
    let limit: Int
    let total: Int
}

struct PaginatedResponse<T: Decodable>: Decodable {
    let data: [T]
    let pagination: Pagination
}

struct APIError: Decodable {
    let detail: String
}

// MARK: - Enums

enum ParcelStatus: String, CaseIterable {
    case pending
    case assigned
    case inTransit = "in_transit"
    case outForDelivery = "out_for_delivery"
    case delivered
    case failed

    var displayName: String {
        switch self {
        case .pending: return "Pending"
        case .assigned: return "Assigned"
        case .inTransit: return "In Transit"
        case .outForDelivery: return "Out for Delivery"
        case .delivered: return "Delivered"
        case .failed: return "Failed"
        }
    }

    var isTerminal: Bool { self == .delivered || self == .failed }

    static let orderedStatuses: [ParcelStatus] = [.pending, .assigned, .inTransit, .outForDelivery, .delivered]
}

enum UserRole: String {
    case admin, dispatcher, courier, customer, smoke

    var canManageParcels: Bool { self == .admin || self == .dispatcher }
    var canViewRoutes: Bool { self == .admin || self == .dispatcher }
    var isCustomer: Bool { self == .customer }
    var isCourier: Bool { self == .courier }
}

// MARK: - Demo Accounts

struct DemoAccount {
    let role: String
    let label: String
    let email: String
    let name: String
    let uid: String
    static let password = "Del@seed2026!"  // must match backend seed-fn.js SEED_PASSWORD (<Slug>@seed2026!)
}

let demoAccounts: [DemoAccount] = [
    DemoAccount(role: "admin", label: "Admin", email: "admin@del.io", name: "Priya Admins", uid: "del-adm-001"),
    DemoAccount(role: "dispatcher", label: "Dispatcher", email: "dispatch@del.io", name: "Omar Dispatch", uid: "del-dsp-001"),
    DemoAccount(role: "courier", label: "Courier", email: "courier@del.io", name: "Lena Courier", uid: "del-cur-001"),
    DemoAccount(role: "customer", label: "Customer", email: "customer@del.io", name: "Sam Customer", uid: "del-cus-001"),
]
