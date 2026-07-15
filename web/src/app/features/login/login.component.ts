import { Component, inject, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { Router } from '@angular/router';
import { AuthService } from '../../core/services/auth.service';
import { environment } from '../../../environments/environment';

@Component({
  selector: 'app-login',
  imports: [FormsModule],
  templateUrl: './login.component.html',
  styles: [`
    .login-wrap {
      min-height: 100vh; display: flex; align-items: center;
      justify-content: center; background: var(--bg); padding: 24px;
    }
    .login-card {
      width: 100%; max-width: 420px;
      background: var(--surface); border: 1px solid var(--border);
      border-radius: var(--radius-lg); box-shadow: var(--shadow-md); padding: 40px;
    }
    .login-header { text-align: center; margin-bottom: 32px; }
    .login-logo { font-size: 40px; margin-bottom: 8px; }
    h1 { font-size: 22px; font-weight: 700; color: var(--gray-900); margin-bottom: 4px; }
    .login-sub { font-size: 14px; color: var(--text-muted); }
    .login-btn { width: 100%; justify-content: center; padding: 10px; font-size: 15px; }
  `],
})
export class LoginComponent {
  private readonly auth = inject(AuthService);
  private readonly router = inject(Router);

  protected email = '';
  protected password = '';
  protected loading = signal(false);
  protected error = signal('');
  protected readonly enableDemo = environment.enableDemoLogins;
  protected readonly demoAccounts = environment.demoAccounts;

  protected fill(email: string, password: string): void {
    this.email = email;
    this.password = password;
    this.error.set('');
  }

  // One-click demo login: fill the credentials AND sign in (better for a live demo than fill-only).
  protected demoLogin(email: string, password: string): void {
    this.fill(email, password);
    this.submit();
  }

  protected submit(): void {
    if (!this.email || !this.password) {
      this.error.set('Please enter your email and password.');
      return;
    }
    this.loading.set(true);
    this.error.set('');
    this.auth.login(this.email, this.password).subscribe({
      next: () => { this.router.navigate(['/dashboard']); },
      error: (err) => {
        this.error.set(err?.error?.detail ?? 'Login failed. Please check your credentials.');
        this.loading.set(false);
      },
    });
  }
}
