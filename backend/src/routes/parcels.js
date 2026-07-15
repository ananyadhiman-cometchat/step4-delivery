const router = require('express').Router();
const { v4: uuidv4 } = require('uuid');
const db = require('../db/index');
const { requireAuth, requireRole } = require('../middleware/auth');
const { parsePagination, paginated } = require('../lib/paginate');

const STATUS_TO_EVENT = {
  assigned: 'assigned',
  in_transit: 'in_transit',
  out_for_delivery: 'out_for_delivery',
  delivered: 'delivered',
  failed: 'failed',
};

function generateTrackingNumber() {
  const date = new Date().toISOString().slice(0, 10).replace(/-/g, '');
  const prefix = `DEL-${date}-`;
  const count = db.prepare("SELECT COUNT(*) as cnt FROM parcels WHERE tracking_number LIKE ?")
    .get(`${prefix}%`).cnt;
  return `${prefix}${String(count + 1).padStart(3, '0')}`;
}

function logEvent(parcelId, actorUid, eventType, note = null) {
  db.prepare(`
    INSERT INTO parcel_events (id, parcel_id, actor_uid, event_type, note, occurred_at)
    VALUES (?, ?, ?, ?, ?, strftime('%Y-%m-%dT%H:%M:%SZ','now'))
  `).run(uuidv4(), parcelId, actorUid, eventType, note);
}

// GET /api/parcels
router.get('/', requireAuth, (req, res) => {
  const { page, limit, offset } = parsePagination(req.query);
  const { status, courier_uid, customer_uid } = req.query;
  const user = req.user;

  const conditions = [];
  const params = [];

  // Role-based visibility
  if (user.role === 'courier') {
    conditions.push('p.courier_uid = ?');
    params.push(user.uid);
  } else if (user.role === 'customer') {
    conditions.push('p.customer_uid = ?');
    params.push(user.uid);
  } else if (user.role === 'smoke') {
    // smoke sees nothing writable — limit to own if any
    conditions.push('1=0');
  }

  if (status) { conditions.push('p.status = ?'); params.push(status); }
  if (courier_uid && ['admin', 'dispatcher'].includes(user.role)) {
    conditions.push('p.courier_uid = ?'); params.push(courier_uid);
  }
  if (customer_uid && ['admin', 'dispatcher'].includes(user.role)) {
    conditions.push('p.customer_uid = ?'); params.push(customer_uid);
  }

  const where = conditions.length ? `WHERE ${conditions.join(' AND ')}` : '';

  const total = db.prepare(`SELECT COUNT(*) as cnt FROM parcels p ${where}`).get(...params).cnt;
  const rows = db.prepare(`SELECT p.*, cust.name AS customer_name, cour.name AS courier_name, disp.name AS dispatcher_name
    FROM parcels p
    LEFT JOIN users cust ON cust.uid = p.customer_uid
    LEFT JOIN users cour ON cour.uid = p.courier_uid
    LEFT JOIN users disp ON disp.uid = p.dispatcher_uid
    ${where} ORDER BY p.created_at DESC LIMIT ? OFFSET ?`)
    .all(...params, limit, offset);

  res.json(paginated(rows, total, page, limit));
});

// GET /api/parcels/:id
router.get('/:id', requireAuth, (req, res) => {
  const parcel = db.prepare(`SELECT p.*, cust.name AS customer_name, cour.name AS courier_name, disp.name AS dispatcher_name
    FROM parcels p
    LEFT JOIN users cust ON cust.uid = p.customer_uid
    LEFT JOIN users cour ON cour.uid = p.courier_uid
    LEFT JOIN users disp ON disp.uid = p.dispatcher_uid
    WHERE p.id = ?`).get(req.params.id);
  if (!parcel) return res.status(404).json({ detail: 'Parcel not found' });

  const user = req.user;
  if (user.role === 'courier' && parcel.courier_uid !== user.uid) {
    return res.status(403).json({ detail: 'Not your parcel' });
  }
  if (user.role === 'customer' && parcel.customer_uid !== user.uid) {
    return res.status(403).json({ detail: 'Not your parcel' });
  }

  res.json(parcel);
});

// POST /api/parcels
router.post('/', requireAuth, requireRole('admin', 'dispatcher'), (req, res) => {
  const { description, declared_value, pickup_address, delivery_address,
    customer_uid, estimated_delivery } = req.body || {};

  if (!description || !declared_value || !pickup_address || !delivery_address ||
      !customer_uid || !estimated_delivery) {
    return res.status(422).json({ detail: 'description, declared_value, pickup_address, delivery_address, customer_uid, and estimated_delivery are required' });
  }

  const customer = db.prepare('SELECT uid FROM users WHERE uid = ? AND role = ?').get(customer_uid, 'customer');
  if (!customer) return res.status(422).json({ detail: 'customer_uid must reference an existing customer' });

  const id = uuidv4();
  const tracking_number = generateTrackingNumber();

  db.prepare(`
    INSERT INTO parcels
      (id, tracking_number, customer_uid, dispatcher_uid, status,
       description, declared_value, pickup_address, delivery_address,
       estimated_delivery, created_at)
    VALUES (?, ?, ?, ?, 'pending', ?, ?, ?, ?, ?, strftime('%Y-%m-%dT%H:%M:%SZ','now'))
  `).run(id, tracking_number, customer_uid, req.user.uid,
    description, String(declared_value), pickup_address, delivery_address, estimated_delivery);

  logEvent(id, req.user.uid, 'created');

  const parcel = db.prepare('SELECT * FROM parcels WHERE id = ?').get(id);
  res.status(201).json(parcel);
});

// PATCH /api/parcels/:id
router.patch('/:id', requireAuth, (req, res) => {
  const parcel = db.prepare('SELECT * FROM parcels WHERE id = ?').get(req.params.id);
  if (!parcel) return res.status(404).json({ detail: 'Parcel not found' });

  const user = req.user;
  const { status, courier_uid, note } = req.body || {};

  // Courier can only update their own parcel's status + note
  if (user.role === 'courier') {
    if (parcel.courier_uid !== user.uid) {
      return res.status(403).json({ detail: 'Not your parcel' });
    }
    if (courier_uid !== undefined) {
      return res.status(403).json({ detail: 'Couriers cannot reassign parcels' });
    }
  } else if (!['admin', 'dispatcher'].includes(user.role)) {
    return res.status(403).json({ detail: 'Insufficient permissions' });
  }

  const updates = {};
  const events = [];

  if (status !== undefined) {
    const validStatuses = ['pending','assigned','in_transit','out_for_delivery','delivered','failed'];
    if (!validStatuses.includes(status)) {
      return res.status(422).json({ detail: `Invalid status. Must be one of: ${validStatuses.join(', ')}` });
    }
    updates.status = status;
    if (STATUS_TO_EVENT[status]) events.push({ type: STATUS_TO_EVENT[status], note: null });
    if (status === 'delivered') updates.delivered_at = new Date().toISOString();
  }

  if (courier_uid !== undefined) {
    const courier = db.prepare('SELECT uid FROM users WHERE uid = ? AND role = ?').get(courier_uid, 'courier');
    if (!courier) return res.status(422).json({ detail: 'courier_uid must reference an existing courier' });
    updates.courier_uid = courier_uid;
    if (updates.status !== 'assigned') {
      updates.status = 'assigned';
      events.push({ type: 'assigned', note: null });
    }
  }

  if (note !== undefined && note !== null) {
    events.push({ type: 'note_added', note });
  }

  if (Object.keys(updates).length > 0) {
    const setClauses = Object.keys(updates).map(k => `${k} = ?`).join(', ');
    db.prepare(`UPDATE parcels SET ${setClauses} WHERE id = ?`)
      .run(...Object.values(updates), parcel.id);
  }

  for (const ev of events) {
    logEvent(parcel.id, user.uid, ev.type, ev.note);
  }

  const updated = db.prepare('SELECT * FROM parcels WHERE id = ?').get(parcel.id);
  res.json(updated);
});

// GET /api/parcels/:id/events
router.get('/:id/events', requireAuth, (req, res) => {
  const parcel = db.prepare('SELECT * FROM parcels WHERE id = ?').get(req.params.id);
  if (!parcel) return res.status(404).json({ detail: 'Parcel not found' });

  const user = req.user;
  if (user.role === 'courier' && parcel.courier_uid !== user.uid) {
    return res.status(403).json({ detail: 'Not your parcel' });
  }
  if (user.role === 'customer' && parcel.customer_uid !== user.uid) {
    return res.status(403).json({ detail: 'Not your parcel' });
  }

  const { page, limit, offset } = parsePagination(req.query);
  const total = db.prepare('SELECT COUNT(*) as cnt FROM parcel_events WHERE parcel_id = ?').get(parcel.id).cnt;
  const rows = db.prepare('SELECT * FROM parcel_events WHERE parcel_id = ? ORDER BY occurred_at ASC LIMIT ? OFFSET ?')
    .all(parcel.id, limit, offset);

  res.json(paginated(rows, total, page, limit));
});

module.exports = router;
