import { Component, inject, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { HttpClient } from '@angular/common/http';
import { AuthService } from '../../core/services/auth.service';

@Component({
  selector: 'app-profile',
  imports: [FormsModule],
  templateUrl: './profile.component.html',
  styles: [``],
})
export class ProfileComponent {
  protected readonly auth = inject(AuthService);
  private readonly http = inject(HttpClient);

  protected name = signal(this.auth.currentUser()?.name ?? '');
  protected avatarUrl = signal(this.auth.currentUser()?.avatar_url ?? '');
  protected saving = signal(false);
  protected error = signal('');
  protected success = signal('');

  protected save(): void {
    const user = this.auth.currentUser();
    if (!user) return;
    this.saving.set(true);
    this.error.set('');
    this.success.set('');
    this.http.patch(`/api/users/${user.uid}`, { name: this.name(), avatar_url: this.avatarUrl() }).subscribe({
      next: () => {
        this.success.set('Profile updated.');
        this.saving.set(false);
      },
      error: err => {
        this.error.set(err?.error?.detail ?? 'Update failed.');
        this.saving.set(false);
      },
    });
  }
}
