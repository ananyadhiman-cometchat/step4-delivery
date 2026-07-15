const router = require('express').Router();
const bcrypt = require('bcryptjs');
const { v4: uuidv4 } = require('uuid');
const db = require('../db/index');
const { sign } = require('../lib/jwt');

const VALID_ROLES = ['admin', 'dispatcher', 'courier', 'customer', 'smoke'];

const UID_PREFIXES = {
  admin: 'del-adm-',
  dispatcher: 'del-dsp-',
  courier: 'del-cur-',
  customer: 'del-cus-',
  smoke: 'del-smk-',
};

function safeUser(u) {
  // Login response = the user's OWN record, so include their email (all clients' User models expect it;
  // omitting it made strict decoders — iOS Codable — fail with "data couldn't be read (missing)" and left
  // Android's non-null email null). This is the self record only; other-user listings use users.js's safeUser.
  return { uid: u.uid, name: u.name, email: u.email, role: u.role, avatar_url: u.avatar_url || null };
}

function buildResponse(user) {
  const token = sign({ sub: user.uid, role: user.role });
  return {
    token,
    cometchat_auth_token: '',
    user: safeUser(user),
  };
}

router.post('/login', (req, res) => {
  const { email, password } = req.body || {};
  if (!email || !password) {
    return res.status(422).json({ detail: 'email and password are required' });
  }

  const user = db.prepare('SELECT * FROM users WHERE email = ?').get(email.trim().toLowerCase());
  if (!user) return res.status(401).json({ detail: 'Invalid credentials' });
  if (user.status !== 'active') return res.status(403).json({ detail: 'Account is not active' });

  const valid = bcrypt.compareSync(password, user.password_hash);
  if (!valid) return res.status(401).json({ detail: 'Invalid credentials' });

  res.json(buildResponse(user));
});

router.post('/signup', (req, res) => {
  const { email, password, name, role } = req.body || {};
  if (!email || !password || !name || !role) {
    return res.status(422).json({ detail: 'email, password, name, and role are required' });
  }
  if (!VALID_ROLES.includes(role)) {
    return res.status(422).json({ detail: `role must be one of: ${VALID_ROLES.join(', ')}` });
  }
  if (password.length < 6) {
    return res.status(422).json({ detail: 'password must be at least 6 characters' });
  }

  const existing = db.prepare('SELECT uid FROM users WHERE email = ?').get(email.trim().toLowerCase());
  if (existing) return res.status(422).json({ detail: 'Email already registered' });

  const prefix = UID_PREFIXES[role];
  const uid = prefix + uuidv4().replace(/-/g, '').slice(0, 8);
  const password_hash = bcrypt.hashSync(password, 10);

  db.prepare(`
    INSERT INTO users (uid, name, email, password_hash, role, status, created_at)
    VALUES (?, ?, ?, ?, ?, 'active', strftime('%Y-%m-%dT%H:%M:%SZ','now'))
  `).run(uid, name.trim(), email.trim().toLowerCase(), password_hash, role);

  const user = db.prepare('SELECT * FROM users WHERE uid = ?').get(uid);
  res.status(201).json(buildResponse(user));
});

module.exports = router;
