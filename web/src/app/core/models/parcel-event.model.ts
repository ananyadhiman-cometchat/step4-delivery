export type EventType =
  | 'created'
  | 'assigned'
  | 'picked_up'
  | 'in_transit'
  | 'out_for_delivery'
  | 'delivered'
  | 'failed'
  | 'note_added';

export interface ParcelEvent {
  id: string;
  parcel_id: string;
  actor_uid: string;
  event_type: EventType;
  note: string | null;
  occurred_at: string;
}
