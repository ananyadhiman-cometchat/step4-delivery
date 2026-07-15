import { Component, inject, signal, OnInit } from '@angular/core';
import { ActivatedRoute, RouterLink } from '@angular/router';
import { FormsModule } from '@angular/forms';
import { SlicePipe, TitleCasePipe } from '@angular/common';
import { AuthService } from '../../../core/services/auth.service';
import { ParcelService } from '../../../core/services/parcel.service';
import { Parcel, ParcelStatus, PARCEL_STATUS_LABELS } from '../../../core/models/parcel.model';
import { ParcelEvent } from '../../../core/models/parcel-event.model';

@Component({
  selector: 'app-parcel-detail',
  imports: [RouterLink, FormsModule, SlicePipe, TitleCasePipe],
  templateUrl: './parcel-detail.component.html',
  styles: [``],
})
export class ParcelDetailComponent implements OnInit {
  private readonly route = inject(ActivatedRoute);
  private readonly auth = inject(AuthService);
  private readonly parcelSvc = inject(ParcelService);

  protected parcel = signal<Parcel | null>(null);
  protected events = signal<ParcelEvent[]>([]);
  protected loading = signal(true);
  protected saving = signal(false);
  protected error = signal('');
  protected successMsg = signal('');

  protected newStatus = signal<ParcelStatus | ''>('');
  protected newCourierUid = signal('');
  protected note = signal('');

  protected readonly statusLabels = PARCEL_STATUS_LABELS;

  protected get user() { return this.auth.currentUser(); }

  protected get canAssign(): boolean {
    const role = this.user?.role;
    return role === 'admin' || role === 'dispatcher';
  }

  protected get courierStatuses(): ParcelStatus[] {
    return ['picked_up', 'in_transit', 'out_for_delivery', 'delivered', 'failed'] as never;
  }

  protected get dispatcherStatuses(): ParcelStatus[] {
    return ['pending', 'assigned', 'in_transit', 'out_for_delivery', 'delivered', 'failed'];
  }

  protected get availableStatuses(): ParcelStatus[] {
    const role = this.user?.role;
    if (role === 'courier') return this.courierStatuses;
    if (role === 'admin' || role === 'dispatcher') return this.dispatcherStatuses;
    return [];
  }

  ngOnInit(): void {
    const id = this.route.snapshot.paramMap.get('id');
    if (!id) return;
    this.loadParcel(id);
  }

  private loadParcel(id: string): void {
    this.loading.set(true);
    this.parcelSvc.getParcel(id).subscribe({
      next: p => {
        this.parcel.set(p);
        this.newStatus.set(p.status);
        this.loading.set(false);
        this.loadEvents(id);
      },
      error: err => {
        this.error.set(err?.error?.detail ?? 'Failed to load parcel.');
        this.loading.set(false);
      },
    });
  }

  private loadEvents(id: string): void {
    this.parcelSvc.getParcelEvents(id).subscribe({
      next: res => this.events.set(res.data),
      error: () => {},
    });
  }

  protected save(): void {
    const parcel = this.parcel();
    if (!parcel) return;
    this.saving.set(true);
    this.error.set('');
    this.successMsg.set('');

    const body: { status?: ParcelStatus; courier_uid?: string; note?: string } = {};
    if (this.newStatus() && this.newStatus() !== parcel.status) body.status = this.newStatus() as ParcelStatus;
    if (this.canAssign && this.newCourierUid()) body.courier_uid = this.newCourierUid();
    if (this.note()) body.note = this.note();

    this.parcelSvc.updateParcel(parcel.id, body).subscribe({
      next: updated => {
        this.parcel.set(updated);
        this.note.set('');
        this.successMsg.set('Parcel updated successfully.');
        this.saving.set(false);
        this.loadEvents(parcel.id);
      },
      error: err => {
        this.error.set(err?.error?.detail ?? 'Update failed.');
        this.saving.set(false);
      },
    });
  }
}
