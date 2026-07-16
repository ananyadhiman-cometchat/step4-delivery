package com.del.delivery.data.model

import com.google.gson.annotations.SerializedName

data class User(
    val uid: String,
    val name: String,
    val email: String,
    val role: String,
    @SerializedName("avatar_url") val avatarUrl: String?,
    val phone: String?,
    val status: String = "active"
)

data class LoginRequest(
    val email: String,
    val password: String
)

data class SignupRequest(
    val email: String,
    val password: String,
    val name: String,
    val role: String
)

data class AuthResponse(
    val token: String,
    @SerializedName("cometchat_auth_token") val cometchatAuthToken: String,
    val user: User
)

data class Parcel(
    val id: String,
    @SerializedName("tracking_number") val trackingNumber: String,
    @SerializedName("customer_uid") val customerUid: String,
    @SerializedName("courier_uid") val courierUid: String?,
    @SerializedName("dispatcher_uid") val dispatcherUid: String,
    val status: String,
    val description: String,
    @SerializedName("declared_value") val declaredValue: String,
    @SerializedName("pickup_address") val pickupAddress: String,
    @SerializedName("delivery_address") val deliveryAddress: String,
    @SerializedName("estimated_delivery") val estimatedDelivery: String,
    @SerializedName("delivered_at") val deliveredAt: String?,
    @SerializedName("created_at") val createdAt: String,
    @SerializedName("customer_name") val customerName: String? = null,   // resolved by the API's users join
    @SerializedName("courier_name") val courierName: String? = null,
    @SerializedName("dispatcher_name") val dispatcherName: String? = null
)

data class ParcelEvent(
    val id: String,
    @SerializedName("parcel_id") val parcelId: String,
    @SerializedName("actor_uid") val actorUid: String,
    @SerializedName("event_type") val eventType: String,
    val note: String?,
    @SerializedName("occurred_at") val occurredAt: String
)

data class Route(
    val id: String,
    @SerializedName("courier_uid") val courierUid: String,
    val date: String,
    @SerializedName("parcel_ids") val parcelIds: List<String>,
    val status: String,
    @SerializedName("created_by_uid") val createdByUid: String,
    @SerializedName("created_at") val createdAt: String
)

data class Pagination(
    val page: Int,
    val limit: Int,
    val total: Int
)

data class PaginatedResponse<T>(
    val data: List<T>,
    val pagination: Pagination
)

data class ErrorResponse(
    val detail: String
)

data class PatchParcelRequest(
    val status: String? = null,
    @SerializedName("courier_uid") val courierUid: String? = null,
    val note: String? = null
)

data class CreateParcelRequest(
    val description: String,
    @SerializedName("declared_value") val declaredValue: String,
    @SerializedName("pickup_address") val pickupAddress: String,
    @SerializedName("delivery_address") val deliveryAddress: String,
    @SerializedName("customer_uid") val customerUid: String,
    @SerializedName("estimated_delivery") val estimatedDelivery: String
)

data class CreateRouteRequest(
    @SerializedName("courier_uid") val courierUid: String,
    val date: String,
    @SerializedName("parcel_ids") val parcelIds: List<String>
)

data class PatchRouteRequest(
    val status: String? = null,
    @SerializedName("parcel_ids") val parcelIds: List<String>? = null
)

object DemoAccounts {
    const val PASSWORD = "Del@seed2026!"

    data class DemoAccount(val role: String, val label: String, val email: String, val name: String, val uid: String)

    val accounts = listOf(
        DemoAccount("admin", "Admin", "admin@del.io", "Priya Admins", "del-adm-001"),
        DemoAccount("dispatcher", "Dispatcher", "dispatch@del.io", "Omar Dispatch", "del-dsp-001"),
        DemoAccount("courier", "Courier", "courier@del.io", "Lena Courier", "del-cur-001"),
        DemoAccount("customer", "Customer", "customer@del.io", "Sam Customer", "del-cus-001")
    )
}

val PARCEL_STATUS_ORDER = listOf(
    "pending", "assigned", "in_transit", "out_for_delivery", "delivered"
)

val PARCEL_STATUS_LABELS = mapOf(
    "pending" to "Pending",
    "assigned" to "Assigned",
    "in_transit" to "In Transit",
    "out_for_delivery" to "Out for Delivery",
    "delivered" to "Delivered",
    "failed" to "Failed"
)
