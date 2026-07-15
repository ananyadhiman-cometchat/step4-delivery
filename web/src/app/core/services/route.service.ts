import { Injectable } from '@angular/core';
import { HttpClient, HttpParams } from '@angular/common/http';
import { DeliveryRoute, RouteStatus } from '../models/route.model';

interface PaginatedResponse<T> {
  data: T[];
  pagination: { page: number; limit: number; total: number };
}

@Injectable({ providedIn: 'root' })
export class RouteService {
  constructor(private http: HttpClient) {}

  getRoutes(params: { page?: number; limit?: number; courier_uid?: string; date?: string } = {}) {
    let p = new HttpParams();
    if (params.page) p = p.set('page', params.page);
    if (params.limit) p = p.set('limit', params.limit);
    if (params.courier_uid) p = p.set('courier_uid', params.courier_uid);
    if (params.date) p = p.set('date', params.date);
    return this.http.get<PaginatedResponse<DeliveryRoute>>('/api/routes', { params: p });
  }

  getRoute(id: string) {
    return this.http.get<DeliveryRoute>(`/api/routes/${id}`);
  }

  createRoute(body: { courier_uid: string; date: string; parcel_ids: string[] }) {
    return this.http.post<DeliveryRoute>('/api/routes', body);
  }

  updateRoute(id: string, body: { status?: RouteStatus; parcel_ids?: string[] }) {
    return this.http.patch<DeliveryRoute>(`/api/routes/${id}`, body);
  }
}
