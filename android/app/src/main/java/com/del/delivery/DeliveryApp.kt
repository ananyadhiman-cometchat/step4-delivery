package com.del.delivery

import android.app.Application
import com.cometchat.chat.core.CometChat
import com.cometchat.chat.exceptions.CometChatException
import com.cometchat.chat.models.User as CometChatUser
import com.cometchat.uikit.core.CometChatUIKit
import com.cometchat.uikit.core.UIKitSettings

class DeliveryApp : Application() {
    lateinit var container: AppContainer
        private set

    override fun onCreate() {
        super.onCreate()
        container = AppContainer(this)
        initCometChat()
    }

    private fun initCometChat() {
        val settings = UIKitSettings.UIKitSettingsBuilder()
            .setAppId(BuildConfig.COMETCHAT_APP_ID)
            .setRegion(BuildConfig.COMETCHAT_REGION)
            .setAuthKey(BuildConfig.COMETCHAT_AUTH_KEY)
            .subscribePresenceForAllUsers()
            .setEnableCalling(true)
            .build()

        CometChatUIKit.init(this, settings, object : CometChat.CallbackListener<String>() {
            override fun onSuccess(result: String) {
                container.sessionManager.cometchatAuthToken?.let { token ->
                    CometChatUIKit.loginWithAuthToken(
                        token,
                        object : CometChat.CallbackListener<CometChatUser>() {
                            override fun onSuccess(user: CometChatUser) {}
                            override fun onError(e: CometChatException) {}
                        }
                    )
                }
            }
            override fun onError(e: CometChatException) {}
        })
    }
}
