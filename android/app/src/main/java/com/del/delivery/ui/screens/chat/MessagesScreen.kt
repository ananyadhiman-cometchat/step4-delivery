package com.del.delivery.ui.screens.chat

import android.content.Context
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.consumeWindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.statusBars
import androidx.compose.material3.IconButton
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import com.cometchat.chat.constants.CometChatConstants
import com.cometchat.chat.core.Call
import com.cometchat.chat.core.CometChat
import com.cometchat.chat.exceptions.CometChatException
import com.cometchat.chat.models.Group
import com.cometchat.chat.models.User as CometChatUser
import com.cometchat.uikit.compose.calls.CometChatCallActivity
import com.cometchat.uikit.compose.presentation.messagecomposer.ui.CometChatMessageComposer
import com.cometchat.uikit.compose.presentation.messageheader.ui.CometChatMessageHeader
import com.cometchat.uikit.compose.presentation.messagelist.ui.CometChatMessageList

// Start a 1:1 voice/video call. NOTE (v6 gotchas): the kit's CometChatCallButtons is broken (dials the
// first-rendered user), so we wire our own buttons; and chat-sdk 5.x changed the Call ctor arg order to
// (receiverUid, receiverType, callType). initiateCall handles ringing; the UIKit Activity handles the rest.
private fun startCall(context: Context, receiverUid: String, callType: String) {
    val call = Call(receiverUid, CometChatConstants.RECEIVER_TYPE_USER, callType)
    CometChat.initiateCall(call, object : CometChat.CallbackListener<Call>() {
        override fun onSuccess(initiated: Call) {
            CometChatCallActivity.launchOutgoingCallScreen(context, initiated, null)
        }
        override fun onError(e: CometChatException) {}
    })
}

@Composable
fun MessagesScreen(
    userId: String?,
    groupId: String?,
    onBack: () -> Unit
) {
    var user by remember { mutableStateOf<CometChatUser?>(null) }
    var group by remember { mutableStateOf<Group?>(null) }

    LaunchedEffect(userId, groupId) {
        when {
            userId != null -> CometChat.getUser(
                userId,
                object : CometChat.CallbackListener<CometChatUser>() {
                    override fun onSuccess(fetched: CometChatUser) {
                        user = fetched
                        group = null
                    }
                    override fun onError(e: CometChatException) {}
                }
            )
            groupId != null -> CometChat.getGroup(
                groupId,
                object : CometChat.CallbackListener<Group>() {
                    override fun onSuccess(fetched: Group) {
                        group = fetched
                        user = null
                    }
                    override fun onError(e: CometChatException) {}
                }
            )
        }
    }

    if (user != null || group != null) {
        Scaffold(contentWindowInsets = WindowInsets.statusBars) { paddingValues ->
            Column(
                modifier = Modifier
                    .fillMaxSize()
                    .padding(paddingValues)
                    .consumeWindowInsets(paddingValues)
                    .navigationBarsPadding()
                    .imePadding()
            ) {
                CometChatMessageHeader(
                    modifier = Modifier.fillMaxWidth(),
                    user = user,
                    group = group,
                    onBackPress = onBack,
                    auxiliaryView = { headerUser, _ ->
                        if (headerUser != null) {
                            val ctx = LocalContext.current
                            Row {
                                IconButton(onClick = {
                                    startCall(ctx, headerUser.uid, CometChatConstants.CALL_TYPE_AUDIO)
                                }) { Text("📞") }
                                IconButton(onClick = {
                                    startCall(ctx, headerUser.uid, CometChatConstants.CALL_TYPE_VIDEO)
                                }) { Text("📹") }
                            }
                        }
                    }
                )
                CometChatMessageList(
                    modifier = Modifier
                        .fillMaxWidth()
                        .weight(1f),
                    user = user,
                    group = group
                )
                CometChatMessageComposer(
                    modifier = Modifier.fillMaxWidth(),
                    user = user,
                    group = group
                )
            }
        }
    }
}
