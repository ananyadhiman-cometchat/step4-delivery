import { Component, inject, signal, OnInit } from '@angular/core';
import { ActivatedRoute, RouterLink } from '@angular/router';
import { SlicePipe, TitleCasePipe } from '@angular/common';
import { ParcelService } from '../../core/services/parcel.service';
import { Parcel, PARCEL_STATUS_LABELS } from '../../core/models/parcel.model';
import { ParcelEvent } from '../../core/models/parcel-event.model';

@Component({
  selector: 'app-track',
  imports: [RouterLink, SlicePipe, TitleCasePipe],
  templateUrl: './track.component.html',
  styles: [``],
})
export class TrackComponent implements OnInit {
  private readonly route = inject(ActivatedRoute);
  private readonly parcelSvc = inject(ParcelService);

  protected parcel = signal<Parcel | null>(null);
  protected events = signal<ParcelEvent[]>([]);
  protected loading = signal(true);
  protected error = signal('');
  protected readonly statusLabels = PARCEL_STATUS_LABELS;

  ngOnInit(): void {
    const id = this.route.snapshot.paramMap.get('id');
    if (!id) { this.error.set('No parcel ID provided.'); this.loading.set(false); return; }
    this.parcelSvc.getParcel(id).subscribe({
      next: p => {
        this.parcel.set(p);
        this.loading.set(false);
        this.parcelSvc.getParcelEvents(id).subscribe({ next: r => this.events.set(r.data) });
      },
      error: err => {
        this.error.set(err?.error?.detail ?? 'Parcel not found.');
        this.loading.set(false);
      },
    });
  }

  protected get progressSteps() {
    const all = ['pending', 'assigned', 'in_transit', 'out_for_delivery', 'delivered'];
    const current = this.parcel()?.status ?? 'pending';
    const currentIdx = all.indexOf(current as string);
    return all.map((s, i) => ({
      key: s,
      label: PARCEL_STATUS_LABELS[s as keyof typeof PARCEL_STATUS_LABELS] ?? s,
      done: i <= currentIdx,
    }));
  }
}
