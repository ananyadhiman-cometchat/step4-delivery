package com.del.delivery

import android.content.Context
import com.del.delivery.data.api.RetrofitClient
import com.del.delivery.data.local.SessionManager
import com.del.delivery.data.repository.AuthRepository
import com.del.delivery.data.repository.ParcelRepository
import com.del.delivery.data.repository.RouteRepository

class AppContainer(context: Context) {
    val sessionManager = SessionManager(context)

    private val apiService by lazy { RetrofitClient.create(sessionManager) }

    val authRepository by lazy { AuthRepository(apiService, sessionManager) }
    val parcelRepository by lazy { ParcelRepository(apiService) }
    val routeRepository by lazy { RouteRepository(apiService) }
}
