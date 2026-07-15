import { Component, inject } from '@angular/core';
import { RouterLink, RouterLinkActive } from '@angular/router';
import { AuthService } from '../../../core/services/auth.service';

@Component({
  selector: 'app-navbar',
  imports: [RouterLink, RouterLinkActive],
  templateUrl: './navbar.component.html',
  styles: [`
    nav {
      position: fixed; top: 0; left: 0; right: 0; height: 60px;
      background: var(--surface); border-bottom: 1px solid var(--border);
      display: flex; align-items: center; padding: 0 24px; gap: 0;
      z-index: 100; box-shadow: var(--shadow);
    }
    .brand {
      font-size: 18px; font-weight: 700; color: var(--primary);
      margin-right: 32px; text-decoration: none; letter-spacing: -.5px;
      display: flex; align-items: center; gap: 8px;
    }
    .nav-links { display: flex; gap: 4px; flex: 1; }
    .nav-link {
      padding: 6px 12px; border-radius: var(--radius);
      font-size: 14px; color: var(--gray-600); font-weight: 500;
      text-decoration: none; transition: all .15s;
      &:hover { background: var(--gray-100); color: var(--text); }
      &.active { background: var(--primary-light); color: var(--primary); }
    }
    .nav-right { display: flex; align-items: center; gap: 12px; margin-left: auto; }
    .user-info { font-size: 13px; color: var(--text-muted); }
    .role-badge {
      display: inline-block; padding: 2px 8px; border-radius: 999px;
      font-size: 11px; font-weight: 600; text-transform: capitalize;
    }
    .logout-btn {
      padding: 6px 14px; border: 1px solid var(--border); border-radius: var(--radius);
      background: transparent; font-size: 13px; cursor: pointer; color: var(--gray-600);
      font-weight: 500; transition: all .15s;
      &:hover { background: var(--danger-bg); border-color: var(--danger); color: var(--danger); }
    }
  `],
})
export class NavbarComponent {
  protected readonly auth = inject(AuthService);

  protected get navLinks() {
    const role = this.auth.currentUser()?.role;
    const links = [{ path: '/dashboard', label: 'Dashboard' }];
    if (role === 'admin' || role === 'dispatcher' || role === 'courier') {
      links.push({ path: '/parcels', label: 'Parcels' });
    }
    if (role === 'customer') {
      links.push({ path: '/parcels', label: 'My Parcel' });
    }
    if (role === 'admin' || role === 'dispatcher') {
      links.push({ path: '/routes', label: 'Routes' });
    }
    links.push({ path: '/conversations', label: 'Conversations' });
    return links;
  }

  protected logout(): void {
    this.auth.logout();
  }
}
