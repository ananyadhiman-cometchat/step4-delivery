package com.del.delivery.data.repository

import com.del.delivery.data.api.ApiService
import com.del.delivery.data.api.NetworkResult
import com.del.delivery.data.model.CreateRouteRequest
import com.del.delivery.data.model.ErrorResponse
import com.del.delivery.data.model.PaginatedResponse
import com.del.delivery.data.model.PatchRouteRequest
import com.del.delivery.data.model.Route
import com.google.gson.Gson
import java.io.IOException

class RouteRepository(private val api: ApiService) {

    private val gson = Gson()

    suspend fun getRoutes(
        page: Int = 1,
        limit: Int = 20,
        courierUid: String? = null,
        date: String? = null
    ): NetworkResult<PaginatedResponse<Route>> = safeCall {
        api.getRoutes(page, limit, courierUid, date)
    }

    suspend fun getRoute(id: String): NetworkResult<Route> = safeCall { api.getRoute(id) }

    suspend fun createRoute(request: CreateRouteRequest): NetworkResult<Route> =
        safeCall { api.createRoute(request) }

    suspend fun patchRoute(id: String, request: PatchRouteRequest): NetworkResult<Route> =
        safeCall { api.patchRoute(id, request) }

    private suspend fun <T> safeCall(call: suspend () -> retrofit2.Response<T>): NetworkResult<T> {
        return try {
            val response = call()
            if (response.isSuccessful) {
                response.body()?.let { NetworkResult.Success(it) }
                    ?: NetworkResult.Error("Empty response")
            } else {
                val detail = runCatching {
                    gson.fromJson(response.errorBody()?.string(), ErrorResponse::class.java).detail
                }.getOrDefault("Error ${response.code()}")
                NetworkResult.Error(detail, response.code())
            }
        } catch (e: IOException) {
            NetworkResult.Error("Network error: ${e.message}")
        } catch (e: Exception) {
            NetworkResult.Error(e.message ?: "Unexpected error")
        }
    }
}
