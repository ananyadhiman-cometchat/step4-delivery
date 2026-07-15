import { Injectable, signal } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Router } from '@angular/router';
import { tap } from 'rxjs/operators';
import { AuthUser, AuthResponse } from '../models/user.model';
import { CometChatUIKit } from '@cometchat/chat-uikit-angular';

const TOKEN_KEY = 'del_jwt';
const USER_KEY = 'del_user';
const CC_TOKEN_KEY = 'del_cc_token';

@Injectable({ providedIn: 'root' })
export class AuthService {
  readonly currentUser = signal<AuthUser | null>(this.loadUser());
  readonly isAuthenticated = signal<boolean>(!!this.loadToken());

  constructor(private http: HttpClient, private router: Router) {}

  private loadToken(): string | null {
    return typeof localStorage !== 'undefined' ? localStorage.getItem(TOKEN_KEY) : null;
  }

  private loadUser(): AuthUser | null {
    try {
      const stored = typeof localStorage !== 'undefined' ? localStorage.getItem(USER_KEY) : null;
      return stored ? (JSON.parse(stored) as AuthUser) : null;
    } catch {
      return null;
    }
  }

  getToken(): string | null {
    return localStorage.getItem(TOKEN_KEY);
  }

  login(email: string, password: string) {
    return this.http.post<AuthResponse>('/api/auth/login', { email, password }).pipe(
      tap(res => {
        localStorage.setItem(TOKEN_KEY, res.token);
        localStorage.setItem(USER_KEY, JSON.stringify(res.user));
        if (res.cometchat_auth_token) {
          localStorage.setItem(CC_TOKEN_KEY, res.cometchat_auth_token);
        }
        this.currentUser.set(res.user);
        this.isAuthenticated.set(true);
        if (res.cometchat_auth_token) {
          CometChatUIKit.loginWithAuthToken(res.cometchat_auth_token).catch(e =>
            console.warn('[CometChat] login error', e),
          );
        }
      }),
    );
  }

  logout(): void {
    localStorage.removeItem(TOKEN_KEY);
    localStorage.removeItem(USER_KEY);
    localStorage.removeItem(CC_TOKEN_KEY);
    this.currentUser.set(null);
    this.isAuthenticated.set(false);
    CometChatUIKit.logout().catch(e => console.warn('[CometChat] logout error', e));
    this.router.navigate(['/login']);
  }
}
