package com.del.delivery.ui.screens.chat

import androidx.compose.runtime.Composable
import com.cometchat.chat.models.Group
import com.cometchat.chat.models.User as CometChatUser
import com.cometchat.uikit.compose.presentation.conversations.ui.CometChatConversations
import com.del.delivery.data.model.User

@Composable
fun ChatScreen(
    currentUser: User,
    onConversationClick: (userId: String?, groupId: String?) -> Unit
) {
    CometChatConversations(
        onItemClick = { conversation ->
            when (val entity = conversation.conversationWith) {
                is CometChatUser -> onConversationClick(entity.uid, null)
                is Group -> onConversationClick(null, entity.guid)
                else -> {}
            }
        }
    )
}
