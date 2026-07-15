export type RouteStatus = 'planned' | 'active' | 'completed';

export interface DeliveryRoute {
  id: string;
  courier_uid: string;
  date: string;
  parcel_ids: string[];
  status: RouteStatus;
  created_by_uid: string;
  created_at: string;
}
