package com.del.delivery.data.api

import com.del.delivery.data.model.AuthResponse
import com.del.delivery.data.model.CreateParcelRequest
import com.del.delivery.data.model.CreateRouteRequest
import com.del.delivery.data.model.LoginRequest
import com.del.delivery.data.model.Parcel
import com.del.delivery.data.model.ParcelEvent
import com.del.delivery.data.model.PaginatedResponse
import com.del.delivery.data.model.PatchParcelRequest
import com.del.delivery.data.model.PatchRouteRequest
import com.del.delivery.data.model.Route
import com.del.delivery.data.model.SignupRequest
import retrofit2.Response
import retrofit2.http.Body
import retrofit2.http.GET
import retrofit2.http.PATCH
import retrofit2.http.POST
import retrofit2.http.Path
import retrofit2.http.Query

interface ApiService {

    @POST("api/auth/login")
    suspend fun login(@Body request: LoginRequest): Response<AuthResponse>

    @POST("api/auth/signup")
    suspend fun signup(@Body request: SignupRequest): Response<AuthResponse>

    @GET("api/parcels")
    suspend fun getParcels(
        @Query("page") page: Int = 1,
        @Query("limit") limit: Int = 20,
        @Query("status") status: String? = null,
        @Query("courier_uid") courierUid: String? = null,
        @Query("customer_uid") customerUid: String? = null
    ): Response<PaginatedResponse<Parcel>>

    @GET("api/parcels/{id}")
    suspend fun getParcel(@Path("id") id: String): Response<Parcel>

    @POST("api/parcels")
    suspend fun createParcel(@Body request: CreateParcelRequest): Response<Parcel>

    @PATCH("api/parcels/{id}")
    suspend fun patchParcel(
        @Path("id") id: String,
        @Body request: PatchParcelRequest
    ): Response<Parcel>

    @GET("api/parcels/{id}/events")
    suspend fun getParcelEvents(
        @Path("id") id: String,
        @Query("page") page: Int = 1,
        @Query("limit") limit: Int = 50
    ): Response<PaginatedResponse<ParcelEvent>>

    @GET("api/routes")
    suspend fun getRoutes(
        @Query("page") page: Int = 1,
        @Query("limit") limit: Int = 20,
        @Query("courier_uid") courierUid: String? = null,
        @Query("date") date: String? = null
    ): Response<PaginatedResponse<Route>>

    @GET("api/routes/{id}")
    suspend fun getRoute(@Path("id") id: String): Response<Route>

    @POST("api/routes")
    suspend fun createRoute(@Body request: CreateRouteRequest): Response<Route>

    @PATCH("api/routes/{id}")
    suspend fun patchRoute(
        @Path("id") id: String,
        @Body request: PatchRouteRequest
    ): Response<Route>
}
