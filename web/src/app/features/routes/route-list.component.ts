import { Component, inject, signal, OnInit } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { RouterLink } from '@angular/router';
import { TitleCasePipe } from '@angular/common';
import { AuthService } from '../../core/services/auth.service';
import { RouteService } from '../../core/services/route.service';
import { DeliveryRoute } from '../../core/models/route.model';

@Component({
  selector: 'app-route-list',
  imports: [FormsModule, TitleCasePipe],
  templateUrl: './route-list.component.html',
  styles: [``],
})
export class RouteListComponent implements OnInit {
  private readonly auth = inject(AuthService);
  private readonly routeSvc = inject(RouteService);

  protected routes = signal<DeliveryRoute[]>([]);
  protected loading = signal(true);
  protected error = signal('');
  protected total = signal(0);
  protected page = signal(1);
  protected readonly limit = 20;

  // New route form
  protected showForm = signal(false);
  protected formCourierUid = '';
  protected formDate = '';
  protected formParcelIds = '';
  protected formSaving = signal(false);
  protected formError = signal('');

  protected get user() { return this.auth.currentUser(); }

  protected get canCreate(): boolean {
    const role = this.user?.role;
    return role === 'admin' || role === 'dispatcher';
  }

  ngOnInit(): void { this.load(); }

  protected load(): void {
    this.loading.set(true);
    this.routeSvc.getRoutes({ page: this.page(), limit: this.limit }).subscribe({
      next: res => {
        this.routes.set(res.data);
        this.total.set(res.pagination.total);
        this.loading.set(false);
      },
      error: err => {
        this.error.set(err?.error?.detail ?? 'Failed to load routes.');
        this.loading.set(false);
      },
    });
  }

  protected createRoute(): void {
    this.formSaving.set(true);
    this.formError.set('');
    const parcelIds = this.formParcelIds.split(',').map(s => s.trim()).filter(Boolean);
    this.routeSvc.createRoute({
      courier_uid: this.formCourierUid,
      date: this.formDate,
      parcel_ids: parcelIds,
    }).subscribe({
      next: () => {
        this.showForm.set(false);
        this.formCourierUid = '';
        this.formDate = '';
        this.formParcelIds = '';
        this.formSaving.set(false);
        this.load();
      },
      error: err => {
        this.formError.set(err?.error?.detail ?? 'Failed to create route.');
        this.formSaving.set(false);
      },
    });
  }

  protected prevPage(): void {
    if (this.page() > 1) { this.page.update(p => p - 1); this.load(); }
  }

  protected nextPage(): void {
    if (this.page() * this.limit < this.total()) { this.page.update(p => p + 1); this.load(); }
  }

  protected get totalPages(): number { return Math.ceil(this.total() / this.limit); }
}
