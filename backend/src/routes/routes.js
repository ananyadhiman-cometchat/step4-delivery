const router = require('express').Router();
const { v4: uuidv4 } = require('uuid');
const db = require('../db/index');
const { requireAuth, requireRole } = require('../middleware/auth');
const { parsePagination, paginated } = require('../lib/paginate');

function parseParcelIds(raw) {
  try { return JSON.parse(raw || '[]'); } catch { return []; }
}

function routeOut(r) {
  return { ...r, parcel_ids: parseParcelIds(r.parcel_ids) };
}

// GET /api/routes
router.get('/', requireAuth, (req, res) => {
  const { page, limit, offset } = parsePagination(req.query);
  const { courier_uid, date } = req.query;
  const user = req.user;

  const conditions = [];
  const params = [];

  if (user.role === 'courier') {
    conditions.push('r.courier_uid = ?');
    params.push(user.uid);
  } else if (!['admin', 'dispatcher'].includes(user.role)) {
    return res.status(403).json({ detail: 'Insufficient permissions' });
  }

  if (courier_uid && ['admin', 'dispatcher'].includes(user.role)) {
    conditions.push('r.courier_uid = ?'); params.push(courier_uid);
  }
  if (date) { conditions.push('r.date = ?'); params.push(date); }

  const where = conditions.length ? `WHERE ${conditions.join(' AND ')}` : '';

  const total = db.prepare(`SELECT COUNT(*) as cnt FROM routes r ${where}`).get(...params).cnt;
  const rows = db.prepare(`SELECT * FROM routes r ${where} ORDER BY r.date DESC, r.created_at DESC LIMIT ? OFFSET ?`)
    .all(...params, limit, offset);

  res.json(paginated(rows.map(routeOut), total, page, limit));
});

// GET /api/routes/:id
router.get('/:id', requireAuth, (req, res) => {
  const route = db.prepare('SELECT * FROM routes WHERE id = ?').get(req.params.id);
  if (!route) return res.status(404).json({ detail: 'Route not found' });

  const user = req.user;
  if (user.role === 'courier' && route.courier_uid !== user.uid) {
    return res.status(403).json({ detail: 'Not your route' });
  }
  if (!['admin', 'dispatcher', 'courier'].includes(user.role)) {
    return res.status(403).json({ detail: 'Insufficient permissions' });
  }

  res.json(routeOut(route));
});

// POST /api/routes
router.post('/', requireAuth, requireRole('admin', 'dispatcher'), (req, res) => {
  const { courier_uid, date, parcel_ids } = req.body || {};

  if (!courier_uid || !date) {
    return res.status(422).json({ detail: 'courier_uid and date are required' });
  }

  const courier = db.prepare('SELECT uid FROM users WHERE uid = ? AND role = ?').get(courier_uid, 'courier');
  if (!courier) return res.status(422).json({ detail: 'courier_uid must reference an existing courier' });

  if (!/^\d{4}-\d{2}-\d{2}$/.test(date)) {
    return res.status(422).json({ detail: 'date must be in YYYY-MM-DD format' });
  }

  const ids = Array.isArray(parcel_ids) ? parcel_ids : [];
  const id = uuidv4();

  db.prepare(`
    INSERT INTO routes (id, courier_uid, date, parcel_ids, status, created_by_uid, created_at)
    VALUES (?, ?, ?, ?, 'planned', ?, strftime('%Y-%m-%dT%H:%M:%SZ','now'))
  `).run(id, courier_uid, date, JSON.stringify(ids), req.user.uid);

  const route = db.prepare('SELECT * FROM routes WHERE id = ?').get(id);
  res.status(201).json(routeOut(route));
});

// PATCH /api/routes/:id
router.patch('/:id', requireAuth, (req, res) => {
  const route = db.prepare('SELECT * FROM routes WHERE id = ?').get(req.params.id);
  if (!route) return res.status(404).json({ detail: 'Route not found' });

  const user = req.user;
  const { status, parcel_ids } = req.body || {};

  if (user.role === 'courier') {
    if (route.courier_uid !== user.uid) return res.status(403).json({ detail: 'Not your route' });
    if (parcel_ids !== undefined) return res.status(403).json({ detail: 'Couriers cannot modify parcel list' });
  } else if (!['admin', 'dispatcher'].includes(user.role)) {
    return res.status(403).json({ detail: 'Insufficient permissions' });
  }

  const updates = {};
  if (status !== undefined) {
    const validStatuses = ['planned', 'active', 'completed'];
    if (!validStatuses.includes(status)) {
      return res.status(422).json({ detail: `Invalid status. Must be one of: ${validStatuses.join(', ')}` });
    }
    updates.status = status;
  }
  if (parcel_ids !== undefined) {
    if (!Array.isArray(parcel_ids)) return res.status(422).json({ detail: 'parcel_ids must be an array' });
    updates.parcel_ids = JSON.stringify(parcel_ids);
  }

  if (Object.keys(updates).length === 0) {
    return res.status(422).json({ detail: 'No updatable fields provided' });
  }

  const setClauses = Object.keys(updates).map(k => `${k} = ?`).join(', ');
  db.prepare(`UPDATE routes SET ${setClauses} WHERE id = ?`)
    .run(...Object.values(updates), route.id);

  const updated = db.prepare('SELECT * FROM routes WHERE id = ?').get(route.id);
  res.json(routeOut(updated));
});

module.exports = router;
