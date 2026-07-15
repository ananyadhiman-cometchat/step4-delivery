package com.del.delivery.ui.screens.routes

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.lifecycle.ViewModel
import androidx.lifecycle.ViewModelProvider
import androidx.lifecycle.viewModelScope
import com.del.delivery.data.api.NetworkResult
import com.del.delivery.data.local.SessionManager
import com.del.delivery.data.model.Route
import com.del.delivery.data.repository.RouteRepository
import kotlinx.coroutines.launch

data class RouteListUiState(
    val isLoading: Boolean = false,
    val isRefreshing: Boolean = false,
    val routes: List<Route> = emptyList(),
    val error: String? = null,
    val total: Int = 0
)

class RouteListViewModel(
    private val routeRepository: RouteRepository,
    private val sessionManager: SessionManager
) : ViewModel() {

    var state by mutableStateOf(RouteListUiState())
        private set

    val userRole: String get() = sessionManager.currentUser?.role ?: ""

    init {
        loadRoutes()
    }

    fun refresh() {
        state = state.copy(isRefreshing = true)
        loadRoutes(refreshing = true)
    }

    fun loadRoutes(refreshing: Boolean = false) {
        val user = sessionManager.currentUser ?: return
        viewModelScope.launch {
            if (!refreshing) state = state.copy(isLoading = true, error = null)
            val result = when (user.role) {
                "courier" -> routeRepository.getRoutes(courierUid = user.uid)
                else -> routeRepository.getRoutes()
            }
            state = when (result) {
                is NetworkResult.Success -> state.copy(
                    isLoading = false,
                    isRefreshing = false,
                    routes = result.data.data,
                    total = result.data.pagination.total
                )
                is NetworkResult.Error -> state.copy(
                    isLoading = false,
                    isRefreshing = false,
                    error = result.message
                )
                else -> state.copy(isLoading = false, isRefreshing = false)
            }
        }
    }

    class Factory(
        private val routeRepository: RouteRepository,
        private val sessionManager: SessionManager
    ) : ViewModelProvider.Factory {
        @Suppress("UNCHECKED_CAST")
        override fun <T : ViewModel> create(modelClass: Class<T>): T =
            RouteListViewModel(routeRepository, sessionManager) as T
    }
}
