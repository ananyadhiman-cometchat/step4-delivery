import { Component, inject, signal, OnInit } from '@angular/core';
import { RouterLink } from '@angular/router';
import { TitleCasePipe } from '@angular/common';
import { AuthService } from '../../core/services/auth.service';
import { ParcelService } from '../../core/services/parcel.service';
import { RouteService } from '../../core/services/route.service';
import { ParcelStatus } from '../../core/models/parcel.model';

interface StatCard { label: string; value: number; sub?: string; link?: string; cls?: string; }

@Component({
  selector: 'app-dashboard',
  imports: [RouterLink, TitleCasePipe],
  templateUrl: './dashboard.component.html',
  styles: [`
    .welcome { font-size: 24px; font-weight: 700; color: var(--gray-900); margin-bottom: 4px; }
    .welcome-sub { font-size: 14px; color: var(--text-muted); margin-bottom: 28px; }
    .quick-links { display: flex; gap: 12px; flex-wrap: wrap; }
    .quick-link-card {
      flex: 1; min-width: 160px; padding: 20px; background: var(--surface);
      border: 1px solid var(--border); border-radius: var(--radius-lg);
      text-align: center; text-decoration: none; color: var(--text);
      transition: all .15s; font-weight: 500;
      &:hover { border-color: var(--primary); box-shadow: var(--shadow-md); text-decoration: none; }
      .ql-icon { font-size: 28px; margin-bottom: 8px; }
    }
  `],
})
export class DashboardComponent implements OnInit {
  protected readonly auth = inject(AuthService);
  private readonly parcelSvc = inject(ParcelService);
  private readonly routeSvc = inject(RouteService);

  protected stats = signal<StatCard[]>([]);
  protected loading = signal(true);

  ngOnInit(): void {
    const user = this.auth.currentUser();
    if (!user) return;

    const load = (params: Record<string, string | number>) =>
      new Promise<number>(res =>
        this.parcelSvc.getParcels(params as never).subscribe({
          next: r => res(r.pagination.total),
          error: () => res(0),
        }),
      );

    const loadRoutes = (params: Record<string, string>) =>
      new Promise<number>(res =>
        this.routeSvc.getRoutes(params as never).subscribe({
          next: r => res(r.pagination.total),
          error: () => res(0),
        }),
      );

    const role = user.role;

    if (role === 'admin' || role === 'dispatcher') {
      Promise.all([
        load({ status: 'pending', limit: 1 }),
        load({ status: 'in_transit', limit: 1 }),
        load({ status: 'out_for_delivery', limit: 1 }),
        load({ status: 'delivered', limit: 1 }),
        loadRoutes({ status: 'active' } as never),
      ]).then(([pending, inTransit, outForDelivery, delivered, activeRoutes]) => {
        this.stats.set([
          { label: 'Pending', value: pending, link: '/parcels', cls: 'badge-pending' },
          { label: 'In Transit', value: inTransit, link: '/parcels', cls: 'badge-in_transit' },
          { label: 'Out for Delivery', value: outForDelivery, link: '/parcels', cls: 'badge-out_for_delivery' },
          { label: 'Delivered', value: delivered, link: '/parcels', cls: 'badge-delivered' },
          { label: 'Active Routes', value: activeRoutes, link: '/routes', cls: 'badge-active' },
        ]);
        this.loading.set(false);
      });
    } else if (role === 'courier') {
      Promise.all([
        load({ courier_uid: user.uid, status: 'assigned', limit: 1 }),
        load({ courier_uid: user.uid, status: 'in_transit', limit: 1 }),
        load({ courier_uid: user.uid, status: 'delivered', limit: 1 }),
      ]).then(([assigned, inTransit, delivered]) => {
        this.stats.set([
          { label: 'Assigned', value: assigned, link: '/parcels', cls: 'badge-assigned' },
          { label: 'In Transit', value: inTransit, link: '/parcels', cls: 'badge-in_transit' },
          { label: 'Delivered', value: delivered, link: '/parcels', cls: 'badge-delivered' },
        ]);
        this.loading.set(false);
      });
    } else if (role === 'customer') {
      load({ customer_uid: user.uid, limit: 1 }).then(total => {
        this.stats.set([{ label: 'My Parcels', value: total, link: '/parcels' }]);
        this.loading.set(false);
      });
    } else {
      this.loading.set(false);
    }
  }

  protected get quickLinks() {
    const role = this.auth.currentUser()?.role;
    const links = [{ path: '/parcels', icon: '📦', label: 'Parcels' }];
    if (role === 'admin' || role === 'dispatcher') {
      links.push({ path: '/routes', icon: '🗺️', label: 'Routes' });
    }
    links.push({ path: '/chat', icon: '💬', label: 'Conversations' });
    return links;
  }
}
