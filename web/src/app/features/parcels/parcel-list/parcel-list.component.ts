import { Component, inject, signal, OnInit } from '@angular/core';
import { RouterLink } from '@angular/router';
import { FormsModule } from '@angular/forms';
import { SlicePipe } from '@angular/common';
import { AuthService } from '../../../core/services/auth.service';
import { ParcelService } from '../../../core/services/parcel.service';
import { Parcel, ParcelStatus, PARCEL_STATUS_LABELS } from '../../../core/models/parcel.model';

@Component({
  selector: 'app-parcel-list',
  imports: [RouterLink, FormsModule, SlicePipe],
  templateUrl: './parcel-list.component.html',
  styles: [``],
})
export class ParcelListComponent implements OnInit {
  private readonly auth = inject(AuthService);
  private readonly parcelSvc = inject(ParcelService);

  protected parcels = signal<Parcel[]>([]);
  protected loading = signal(true);
  protected error = signal('');
  protected total = signal(0);
  protected page = signal(1);
  protected readonly limit = 20;
  protected statusFilter = signal<ParcelStatus | ''>('');

  protected readonly statusOptions: { value: ParcelStatus | ''; label: string }[] = [
    { value: '', label: 'All Statuses' },
    { value: 'pending', label: 'Pending' },
    { value: 'assigned', label: 'Assigned' },
    { value: 'in_transit', label: 'In Transit' },
    { value: 'out_for_delivery', label: 'Out for Delivery' },
    { value: 'delivered', label: 'Delivered' },
    { value: 'failed', label: 'Failed' },
  ];

  protected readonly statusLabels = PARCEL_STATUS_LABELS;

  protected get user() { return this.auth.currentUser(); }

  ngOnInit(): void { this.load(); }

  protected load(): void {
    this.loading.set(true);
    const user = this.user;
    const params: Record<string, unknown> = {
      page: this.page(),
      limit: this.limit,
      status: this.statusFilter(),
    };
    if (user?.role === 'courier') params['courier_uid'] = user.uid;
    if (user?.role === 'customer') params['customer_uid'] = user.uid;

    this.parcelSvc.getParcels(params as never).subscribe({
      next: res => {
        this.parcels.set(res.data);
        this.total.set(res.pagination.total);
        this.loading.set(false);
      },
      error: err => {
        this.error.set(err?.error?.detail ?? 'Failed to load parcels.');
        this.loading.set(false);
      },
    });
  }

  protected onFilterChange(): void {
    this.page.set(1);
    this.load();
  }

  protected prevPage(): void {
    if (this.page() > 1) { this.page.update(p => p - 1); this.load(); }
  }

  protected nextPage(): void {
    if (this.page() * this.limit < this.total()) { this.page.update(p => p + 1); this.load(); }
  }

  protected get totalPages(): number { return Math.ceil(this.total() / this.limit); }
}
