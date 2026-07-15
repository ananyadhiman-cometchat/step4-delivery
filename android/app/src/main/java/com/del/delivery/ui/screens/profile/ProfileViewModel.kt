package com.del.delivery.ui.screens.profile

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.lifecycle.ViewModel
import androidx.lifecycle.ViewModelProvider
import com.del.delivery.data.local.SessionManager
import com.del.delivery.data.model.User

data class ProfileUiState(
    val user: User? = null
)

class ProfileViewModel(private val sessionManager: SessionManager) : ViewModel() {

    var state by mutableStateOf(ProfileUiState(user = sessionManager.currentUser))
        private set

    fun refresh() {
        state = state.copy(user = sessionManager.currentUser)
    }

    class Factory(private val sessionManager: SessionManager) : ViewModelProvider.Factory {
        @Suppress("UNCHECKED_CAST")
        override fun <T : ViewModel> create(modelClass: Class<T>): T =
            ProfileViewModel(sessionManager) as T
    }
}
