const router = require('express').Router();
const db = require('../db/index');
const { requireAuth, requireRole } = require('../middleware/auth');
const { parsePagination, paginated } = require('../lib/paginate');

function safeUser(u) {
  const { password_hash, ...rest } = u;
  return rest;
}

// List users — admin/dispatcher can list all; couriers/customers can list couriers (for contact)
router.get('/', requireAuth, (req, res) => {
  const { page, limit, offset } = parsePagination(req.query);
  const { role: filterRole } = req.query;
  const user = req.user;

  let where = '1=1';
  const params = [];

  // non-admin/dispatcher callers may only list couriers (to contact)
  if (!['admin', 'dispatcher'].includes(user.role)) {
    where += ' AND u.role = ?';
    params.push('courier');
  } else if (filterRole) {
    where += ' AND u.role = ?';
    params.push(filterRole);
  }

  const total = db.prepare(`SELECT COUNT(*) as cnt FROM users u WHERE ${where}`).get(...params).cnt;
  const rows = db.prepare(`SELECT * FROM users u WHERE ${where} ORDER BY u.created_at DESC LIMIT ? OFFSET ?`)
    .all(...params, limit, offset);

  res.json(paginated(rows.map(safeUser), total, page, limit));
});

// Get single user — admin/dispatcher or self
router.get('/:uid', requireAuth, (req, res) => {
  const { uid } = req.params;
  const user = req.user;

  if (!['admin', 'dispatcher'].includes(user.role) && user.uid !== uid) {
    return res.status(403).json({ detail: 'Insufficient permissions' });
  }

  const target = db.prepare('SELECT * FROM users WHERE uid = ?').get(uid);
  if (!target) return res.status(404).json({ detail: 'User not found' });

  res.json(safeUser(target));
});

// Update own profile (name, avatar_url, phone)
router.patch('/:uid', requireAuth, (req, res) => {
  const { uid } = req.params;
  const user = req.user;

  if (!['admin'].includes(user.role) && user.uid !== uid) {
    return res.status(403).json({ detail: 'Insufficient permissions' });
  }

  const target = db.prepare('SELECT * FROM users WHERE uid = ?').get(uid);
  if (!target) return res.status(404).json({ detail: 'User not found' });

  const { name, avatar_url, phone } = req.body || {};
  const updates = {};
  if (name !== undefined) updates.name = name.trim();
  if (avatar_url !== undefined) updates.avatar_url = avatar_url;
  if (phone !== undefined) updates.phone = phone;

  if (Object.keys(updates).length === 0) {
    return res.status(422).json({ detail: 'No updatable fields provided' });
  }

  const setClauses = Object.keys(updates).map(k => `${k} = ?`).join(', ');
  db.prepare(`UPDATE users SET ${setClauses} WHERE uid = ?`)
    .run(...Object.values(updates), uid);

  const updated = db.prepare('SELECT * FROM users WHERE uid = ?').get(uid);
  res.json(safeUser(updated));
});

module.exports = router;
