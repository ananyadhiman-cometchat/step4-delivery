export type ParcelStatus =
  | 'pending'
  | 'assigned'
  | 'in_transit'
  | 'out_for_delivery'
  | 'delivered'
  | 'failed';

export interface Parcel {
  id: string;
  tracking_number: string;
  customer_uid: string;
  courier_uid: string | null;
  dispatcher_uid: string;
  customer_name?: string | null;   // resolved by the API's users join
  courier_name?: string | null;
  dispatcher_name?: string | null;
  status: ParcelStatus;
  description: string;
  declared_value: string; // Money as string per spec
  pickup_address: string;
  delivery_address: string;
  estimated_delivery: string;
  delivered_at: string | null;
  created_at: string;
}

export const PARCEL_STATUS_LABELS: Record<ParcelStatus, string> = {
  pending: 'Pending',
  assigned: 'Assigned',
  in_transit: 'In Transit',
  out_for_delivery: 'Out for Delivery',
  delivered: 'Delivered',
  failed: 'Failed',
};
