package com.del.delivery.ui.screens.parcels

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.lifecycle.ViewModel
import androidx.lifecycle.ViewModelProvider
import androidx.lifecycle.viewModelScope
import com.del.delivery.data.api.NetworkResult
import com.del.delivery.data.local.SessionManager
import com.del.delivery.data.model.Parcel
import com.del.delivery.data.repository.ParcelRepository
import kotlinx.coroutines.launch

data class ParcelListUiState(
    val isLoading: Boolean = false,
    val isRefreshing: Boolean = false,
    val parcels: List<Parcel> = emptyList(),
    val filterStatus: String? = null,
    val error: String? = null,
    val total: Int = 0
)

class ParcelListViewModel(
    private val parcelRepository: ParcelRepository,
    private val sessionManager: SessionManager
) : ViewModel() {

    var state by mutableStateOf(ParcelListUiState())
        private set

    val userRole: String get() = sessionManager.currentUser?.role ?: ""
    val userUid: String get() = sessionManager.currentUser?.uid ?: ""

    init {
        loadParcels()
    }

    fun setStatusFilter(status: String?) {
        state = state.copy(filterStatus = status)
        loadParcels()
    }

    fun refresh() {
        state = state.copy(isRefreshing = true)
        loadParcels(refreshing = true)
    }

    fun loadParcels(refreshing: Boolean = false) {
        val user = sessionManager.currentUser ?: return
        viewModelScope.launch {
            if (!refreshing) state = state.copy(isLoading = true, error = null)
            val result = when (user.role) {
                "courier" -> parcelRepository.getParcels(
                    status = state.filterStatus,
                    courierUid = user.uid,
                    limit = 100
                )
                "customer" -> parcelRepository.getParcels(
                    status = state.filterStatus,
                    customerUid = user.uid,
                    limit = 100
                )
                else -> parcelRepository.getParcels(
                    status = state.filterStatus,
                    limit = 100
                )
            }
            state = when (result) {
                is NetworkResult.Success -> state.copy(
                    isLoading = false,
                    isRefreshing = false,
                    parcels = result.data.data,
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
        private val parcelRepository: ParcelRepository,
        private val sessionManager: SessionManager
    ) : ViewModelProvider.Factory {
        @Suppress("UNCHECKED_CAST")
        override fun <T : ViewModel> create(modelClass: Class<T>): T =
            ParcelListViewModel(parcelRepository, sessionManager) as T
    }
}
