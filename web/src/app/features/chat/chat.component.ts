import { Component, inject } from '@angular/core';
import { AuthService } from '../../core/services/auth.service';

@Component({
  selector: 'app-chat',
  imports: [],
  template: `
    <div class="page">
      <div class="page-header"><h1>Conversations</h1></div>
      <div class="card">
        <div class="chat-placeholder">
          <div class="chat-icon">💬</div>
          <h2>Messaging coming soon</h2>
          <p>
            Real-time conversations powered by CometChat will be available here.
            You'll be able to message couriers, dispatchers, and customers directly.
          </p>
          @if (auth.currentUser(); as user) {
            <p style="margin-top:12px; font-size:12px; color: var(--gray-400)">
              Logged in as <strong>{{ user.uid }}</strong> ({{ user.role }})
            </p>
          }
        </div>
      </div>
    </div>
  `,
})
export class ChatComponent {
  protected readonly auth = inject(AuthService);
}
