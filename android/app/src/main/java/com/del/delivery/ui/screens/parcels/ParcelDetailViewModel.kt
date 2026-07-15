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
import com.del.delivery.data.model.ParcelEvent
import com.del.delivery.data.model.PatchParcelRequest
import com.del.delivery.data.repository.ParcelRepository
import kotlinx.coroutines.launch

data class ParcelDetailUiState(
    val isLoading: Boolean = false,
    val parcel: Parcel? = null,
    val events: List<ParcelEvent> = emptyList(),
    val isPatching: Boolean = false,
    val error: String? = null,
    val successMessage: String? = null
)

class ParcelDetailViewModel(
    private val parcelRepository: ParcelRepository,
    private val sessionManager: SessionManager,
    private val parcelId: String
) : ViewModel() {

    var state by mutableStateOf(ParcelDetailUiState())
        private set

    val userRole: String get() = sessionManager.currentUser?.role ?: ""
    val userUid: String get() = sessionManager.currentUser?.uid ?: ""

    init {
        load()
    }

    fun load() {
        viewModelScope.launch {
            state = state.copy(isLoading = true, error = null)
            val parcelResult = parcelRepository.getParcel(parcelId)
            val eventsResult = parcelRepository.getParcelEvents(parcelId)

            state = state.copy(
                isLoading = false,
                parcel = (parcelResult as? NetworkResult.Success)?.data,
                events = (eventsResult as? NetworkResult.Success)?.data?.data ?: emptyList(),
                error = (parcelResult as? NetworkResult.Error)?.message
            )
        }
    }

    fun updateStatus(newStatus: String, note: String? = null) {
        viewModelScope.launch {
            state = state.copy(isPatching = true, error = null, successMessage = null)
            val result = parcelRepository.patchParcel(
                parcelId,
                PatchParcelRequest(status = newStatus, note = note?.ifBlank { null })
            )
            state = when (result) {
                is NetworkResult.Success -> state.copy(
                    isPatching = false,
                    parcel = result.data,
                    successMessage = "Status updated to ${newStatus.replace('_', ' ')}"
                )
                is NetworkResult.Error -> state.copy(
                    isPatching = false,
                    error = result.message
                )
                else -> state.copy(isPatching = false)
            }
            if (result is NetworkResult.Success) load()
        }
    }

    fun assignCourier(courierUid: String) {
        viewModelScope.launch {
            state = state.copy(isPatching = true, error = null, successMessage = null)
            val result = parcelRepository.patchParcel(
                parcelId,
                PatchParcelRequest(status = "assigned", courierUid = courierUid)
            )
            state = when (result) {
                is NetworkResult.Success -> state.copy(
                    isPatching = false,
                    parcel = result.data,
                    successMessage = "Courier assigned"
                )
                is NetworkResult.Error -> state.copy(
                    isPatching = false,
                    error = result.message
                )
                else -> state.copy(isPatching = false)
            }
            if (result is NetworkResult.Success) load()
        }
    }

    fun clearMessages() {
        state = state.copy(error = null, successMessage = null)
    }

    class Factory(
        private val parcelRepository: ParcelRepository,
        private val sessionManager: SessionManager,
        private val parcelId: String
    ) : ViewModelProvider.Factory {
        @Suppress("UNCHECKED_CAST")
        override fun <T : ViewModel> create(modelClass: Class<T>): T =
            ParcelDetailViewModel(parcelRepository, sessionManager, parcelId) as T
    }
}
