package com.del.delivery.ui.screens.login

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.lifecycle.ViewModel
import androidx.lifecycle.ViewModelProvider
import androidx.lifecycle.viewModelScope
import com.cometchat.chat.core.CometChat
import com.cometchat.chat.exceptions.CometChatException
import com.cometchat.chat.models.User as CometChatUser
import com.cometchat.uikit.core.CometChatUIKit
import com.del.delivery.data.api.NetworkResult
import com.del.delivery.data.local.SessionManager
import com.del.delivery.data.repository.AuthRepository
import kotlinx.coroutines.channels.Channel
import kotlinx.coroutines.flow.receiveAsFlow
import kotlinx.coroutines.launch

data class LoginUiState(
    val email: String = "",
    val password: String = "",
    val isLoading: Boolean = false,
    val error: String? = null
)

sealed class LoginEffect {
    data object NavigateToHome : LoginEffect()
}

class LoginViewModel(
    private val authRepository: AuthRepository,
    private val sessionManager: SessionManager
) : ViewModel() {

    var state by mutableStateOf(LoginUiState())
        private set

    private val _effects = Channel<LoginEffect>(Channel.BUFFERED)
    val effects = _effects.receiveAsFlow()

    fun onEmailChange(value: String) { state = state.copy(email = value, error = null) }
    fun onPasswordChange(value: String) { state = state.copy(password = value, error = null) }

    fun fillDemo(email: String, password: String) {
        state = state.copy(email = email, password = password, error = null)
    }

    fun login() {
        if (state.email.isBlank() || state.password.isBlank()) {
            state = state.copy(error = "Email and password are required")
            return
        }
        viewModelScope.launch {
            state = state.copy(isLoading = true, error = null)
            when (val result = authRepository.login(state.email.trim(), state.password)) {
                is NetworkResult.Success -> {
                    val data = result.data
                    sessionManager.save(data.token, data.cometchatAuthToken, data.user)
                    CometChatUIKit.loginWithAuthToken(
                        data.cometchatAuthToken,
                        object : CometChat.CallbackListener<CometChatUser>() {
                            override fun onSuccess(user: CometChatUser) {}
                            override fun onError(e: CometChatException) {}
                        }
                    )
                    state = state.copy(isLoading = false)
                    _effects.send(LoginEffect.NavigateToHome)
                }
                is NetworkResult.Error -> {
                    state = state.copy(isLoading = false, error = result.message)
                }
                else -> {}
            }
        }
    }

    class Factory(
        private val authRepository: AuthRepository,
        private val sessionManager: SessionManager
    ) : ViewModelProvider.Factory {
        @Suppress("UNCHECKED_CAST")
        override fun <T : ViewModel> create(modelClass: Class<T>): T =
            LoginViewModel(authRepository, sessionManager) as T
    }
}
