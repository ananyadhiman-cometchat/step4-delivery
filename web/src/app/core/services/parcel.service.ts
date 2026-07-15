import { Injectable } from '@angular/core';
import { HttpClient, HttpParams } from '@angular/common/http';
import { Parcel, ParcelStatus } from '../models/parcel.model';
import { ParcelEvent } from '../models/parcel-event.model';

interface PaginatedResponse<T> {
  data: T[];
  pagination: { page: number; limit: number; total: number };
}

@Injectable({ providedIn: 'root' })
export class ParcelService {
  constructor(private http: HttpClient) {}

  getParcels(params: {
    page?: number;
    limit?: number;
    status?: ParcelStatus | '';
    courier_uid?: string;
    customer_uid?: string;
  } = {}) {
    let p = new HttpParams();
    if (params.page) p = p.set('page', params.page);
    if (params.limit) p = p.set('limit', params.limit);
    if (params.status) p = p.set('status', params.status);
    if (params.courier_uid) p = p.set('courier_uid', params.courier_uid);
    if (params.customer_uid) p = p.set('customer_uid', params.customer_uid);
    return this.http.get<PaginatedResponse<Parcel>>('/api/parcels', { params: p });
  }

  getParcel(id: string) {
    return this.http.get<Parcel>(`/api/parcels/${id}`);
  }

  createParcel(body: {
    description: string;
    declared_value: string;
    pickup_address: string;
    delivery_address: string;
    customer_uid: string;
    estimated_delivery: string;
  }) {
    return this.http.post<Parcel>('/api/parcels', body);
  }

  updateParcel(id: string, body: { status?: ParcelStatus; courier_uid?: string; note?: string }) {
    return this.http.patch<Parcel>(`/api/parcels/${id}`, body);
  }

  getParcelEvents(id: string, page = 1, limit = 50) {
    const params = new HttpParams().set('page', page).set('limit', limit);
    return this.http.get<PaginatedResponse<ParcelEvent>>(`/api/parcels/${id}/events`, { params });
  }
}
