package com.del.delivery.data.repository

import com.del.delivery.data.api.ApiService
import com.del.delivery.data.api.NetworkResult
import com.del.delivery.data.local.SessionManager
import com.del.delivery.data.model.AuthResponse
import com.del.delivery.data.model.ErrorResponse
import com.del.delivery.data.model.LoginRequest
import com.del.delivery.data.model.SignupRequest
import com.google.gson.Gson
import java.io.IOException

class AuthRepository(
    private val api: ApiService,
    private val sessionManager: SessionManager
) {
    private val gson = Gson()

    suspend fun login(email: String, password: String): NetworkResult<AuthResponse> =
        safeCall { api.login(LoginRequest(email, password)) }

    suspend fun signup(email: String, password: String, name: String, role: String): NetworkResult<AuthResponse> =
        safeCall { api.signup(SignupRequest(email, password, name, role)) }

    private suspend fun <T> safeCall(call: suspend () -> retrofit2.Response<T>): NetworkResult<T> {
        return try {
            val response = call()
            if (response.isSuccessful) {
                response.body()?.let { NetworkResult.Success(it) }
                    ?: NetworkResult.Error("Empty response")
            } else {
                val detail = parseError(response.errorBody()?.string())
                NetworkResult.Error(detail, response.code())
            }
        } catch (e: IOException) {
            NetworkResult.Error("Cannot reach server. Check network.")
        } catch (e: Exception) {
            NetworkResult.Error(e.message ?: "Unexpected error")
        }
    }

    private fun parseError(body: String?): String {
        if (body == null) return "Unknown error"
        return runCatching {
            gson.fromJson(body, ErrorResponse::class.java).detail
        }.getOrDefault(body)
    }
}
