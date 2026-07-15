package com.del.delivery.data.repository

import com.del.delivery.data.api.ApiService
import com.del.delivery.data.api.NetworkResult
import com.del.delivery.data.model.CreateParcelRequest
import com.del.delivery.data.model.ErrorResponse
import com.del.delivery.data.model.Parcel
import com.del.delivery.data.model.ParcelEvent
import com.del.delivery.data.model.PaginatedResponse
import com.del.delivery.data.model.PatchParcelRequest
import com.google.gson.Gson
import java.io.IOException

class ParcelRepository(private val api: ApiService) {

    private val gson = Gson()

    suspend fun getParcels(
        page: Int = 1,
        limit: Int = 20,
        status: String? = null,
        courierUid: String? = null,
        customerUid: String? = null
    ): NetworkResult<PaginatedResponse<Parcel>> = safeCall {
        api.getParcels(page, limit, status, courierUid, customerUid)
    }

    suspend fun getParcel(id: String): NetworkResult<Parcel> = safeCall { api.getParcel(id) }

    suspend fun createParcel(request: CreateParcelRequest): NetworkResult<Parcel> =
        safeCall { api.createParcel(request) }

    suspend fun patchParcel(id: String, request: PatchParcelRequest): NetworkResult<Parcel> =
        safeCall { api.patchParcel(id, request) }

    suspend fun getParcelEvents(id: String): NetworkResult<PaginatedResponse<ParcelEvent>> =
        safeCall { api.getParcelEvents(id) }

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
