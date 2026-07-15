package com.del.delivery

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import com.cometchat.chat.core.Call
import com.cometchat.chat.core.CometChat
import com.cometchat.uikit.compose.presentation.incomingcall.ui.CometChatIncomingCall
import com.cometchat.uikit.compose.theme.CometChatTheme
import com.del.delivery.ui.navigation.AppNavHost
import com.del.delivery.ui.theme.DeliveryTheme

class MainActivity : ComponentActivity() {
    private var incomingCall by mutableStateOf<Call?>(null)

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        val container = (application as DeliveryApp).container

        CometChat.addCallListener("main_incoming_call", object : CometChat.CallListener() {
            override fun onIncomingCallReceived(call: Call?) { incomingCall = call }
            override fun onOutgoingCallAccepted(call: Call?) {}
            override fun onOutgoingCallRejected(call: Call?) {}
            override fun onIncomingCallCancelled(call: Call?) { incomingCall = null }
            override fun onCallEndedMessageReceived(call: Call?) { incomingCall = null }
        })

        setContent {
            DeliveryTheme {
                CometChatTheme {
                    Box(Modifier.fillMaxSize()) {
                        AppNavHost(
                            container = container,
                            sessionManager = container.sessionManager
                        )
                        incomingCall?.let { call ->
                            CometChatIncomingCall(
                                call = call,
                                modifier = Modifier.fillMaxSize()
                            )
                        }
                    }
                }
            }
        }
    }

    override fun onDestroy() {
        super.onDestroy()
        CometChat.removeCallListener("main_incoming_call")
    }
}
