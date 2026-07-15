import { Component, inject } from '@angular/core';
import {
  CometChatConversationsComponent,
  CometChatMessageHeaderComponent,
  CometChatMessageListComponent,
  CometChatMessageComposerComponent,
  ChatStateService,
} from '@cometchat/chat-uikit-angular';

@Component({
  selector: 'app-chat',
  standalone: true,
  imports: [
    CometChatConversationsComponent,
    CometChatMessageHeaderComponent,
    CometChatMessageListComponent,
    CometChatMessageComposerComponent,
  ],
  styles: [
    `
      :host {
        display: flex;
        height: calc(100vh - 60px);
        overflow: hidden;
      }
      .sidebar {
        width: 320px;
        flex-shrink: 0;
        border-right: 1px solid var(--border);
        display: flex;
        flex-direction: column;
        overflow: hidden;
      }
      cometchat-conversations {
        flex: 1;
        min-height: 0;
        display: flex;
        flex-direction: column;
        overflow: hidden;
      }
      .pane {
        flex: 1;
        min-width: 0;
        display: flex;
        flex-direction: column;
        overflow: hidden;
      }
      cometchat-message-header {
        flex-shrink: 0;
      }
      cometchat-message-list {
        flex: 1;
        min-height: 0;
        display: flex;
        flex-direction: column;
        overflow: hidden;
      }
      cometchat-message-composer {
        flex-shrink: 0;
      }
      .pane-empty {
        flex: 1;
        display: flex;
        align-items: center;
        justify-content: center;
        color: var(--text-muted);
        font-size: 14px;
      }
    `,
  ],
  template: `
    <div class="sidebar">
      <cometchat-conversations></cometchat-conversations>
    </div>
    <div class="pane">
      @if (chatState.activeUser() || chatState.activeGroup()) {
        <cometchat-message-header></cometchat-message-header>
        <cometchat-message-list></cometchat-message-list>
        <cometchat-message-composer></cometchat-message-composer>
      } @else {
        <div class="pane-empty">Select a conversation to start messaging</div>
      }
    </div>
  `,
})
export class ChatComponent {
  protected readonly chatState = inject(ChatStateService);
}
