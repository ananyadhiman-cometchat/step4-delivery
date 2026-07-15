package com.del.delivery.ui.screens.home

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

data class HomeUiState(
    val isLoading: Boolean = false,
    val parcels: List<Parcel> = emptyList(),
    val error: String? = null
)

class HomeViewModel(
    private val parcelRepository: ParcelRepository,
    private val sessionManager: SessionManager
) : ViewModel() {

    var state by mutableStateOf(HomeUiState())
        private set

    val currentUser get() = sessionManager.currentUser

    init {
        loadParcels()
    }

    fun loadParcels() {
        val user = sessionManager.currentUser ?: return
        viewModelScope.launch {
            state = state.copy(isLoading = true, error = null)
            val result = when (user.role) {
                "courier" -> parcelRepository.getParcels(limit = 50, courierUid = user.uid)
                "customer" -> parcelRepository.getParcels(limit = 50, customerUid = user.uid)
                else -> parcelRepository.getParcels(limit = 50)
            }
            state = when (result) {
                is NetworkResult.Success -> state.copy(
                    isLoading = false,
                    parcels = result.data.data
                )
                is NetworkResult.Error -> state.copy(
                    isLoading = false,
                    error = result.message
                )
                else -> state.copy(isLoading = false)
            }
        }
    }

    class Factory(
        private val parcelRepository: ParcelRepository,
        private val sessionManager: SessionManager
    ) : ViewModelProvider.Factory {
        @Suppress("UNCHECKED_CAST")
        override fun <T : ViewModel> create(modelClass: Class<T>): T =
            HomeViewModel(parcelRepository, sessionManager) as T
    }
}
