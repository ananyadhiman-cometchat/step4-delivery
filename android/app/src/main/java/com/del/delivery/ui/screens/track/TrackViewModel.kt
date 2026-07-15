package com.del.delivery.ui.screens.track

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
import com.del.delivery.data.repository.ParcelRepository
import kotlinx.coroutines.launch

data class TrackUiState(
    val isLoading: Boolean = false,
    val isRefreshing: Boolean = false,
    val parcels: List<Parcel> = emptyList(),
    val selectedParcel: Parcel? = null,
    val events: List<ParcelEvent> = emptyList(),
    val error: String? = null
)

class TrackViewModel(
    private val parcelRepository: ParcelRepository,
    private val sessionManager: SessionManager
) : ViewModel() {

    var state by mutableStateOf(TrackUiState())
        private set

    val currentUser get() = sessionManager.currentUser

    init {
        loadParcels()
    }

    fun refresh() {
        state = state.copy(isRefreshing = true)
        loadParcels(refreshing = true)
    }

    private fun loadParcels(refreshing: Boolean = false) {
        val user = sessionManager.currentUser ?: return
        viewModelScope.launch {
            if (!refreshing) state = state.copy(isLoading = true, error = null)
            val result = parcelRepository.getParcels(customerUid = user.uid, limit = 50)
            when (result) {
                is NetworkResult.Success -> {
                    val parcels = result.data.data
                    val selected = parcels.firstOrNull()
                    state = state.copy(
                        isLoading = false,
                        isRefreshing = false,
                        parcels = parcels,
                        selectedParcel = selected
                    )
                    selected?.let { loadEvents(it.id) }
                }
                is NetworkResult.Error -> state = state.copy(
                    isLoading = false,
                    isRefreshing = false,
                    error = result.message
                )
                else -> state = state.copy(isLoading = false, isRefreshing = false)
            }
        }
    }

    fun selectParcel(parcel: Parcel) {
        state = state.copy(selectedParcel = parcel, events = emptyList())
        loadEvents(parcel.id)
    }

    private fun loadEvents(parcelId: String) {
        viewModelScope.launch {
            val result = parcelRepository.getParcelEvents(parcelId)
            if (result is NetworkResult.Success) {
                state = state.copy(events = result.data.data.sortedByDescending { it.occurredAt })
            }
        }
    }

    class Factory(
        private val parcelRepository: ParcelRepository,
        private val sessionManager: SessionManager
    ) : ViewModelProvider.Factory {
        @Suppress("UNCHECKED_CAST")
        override fun <T : ViewModel> create(modelClass: Class<T>): T =
            TrackViewModel(parcelRepository, sessionManager) as T
    }
}
