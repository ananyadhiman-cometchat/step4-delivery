const { verify } = require('../lib/jwt');
const db = require('../db/index');

function requireAuth(req, res, next) {
  const header = req.headers['authorization'] || '';
  const token = header.startsWith('Bearer ') ? header.slice(7) : null;
  if (!token) return res.status(401).json({ detail: 'Authentication required' });

  let payload;
  try {
    payload = verify(token);
  } catch {
    return res.status(401).json({ detail: 'Invalid or expired token' });
  }

  const user = db.prepare('SELECT * FROM users WHERE uid = ?').get(payload.sub);
  if (!user) return res.status(401).json({ detail: 'User not found' });
  if (user.status !== 'active') return res.status(403).json({ detail: 'Account is not active' });

  req.user = user;
  next();
}

function requireRole(...roles) {
  return (req, res, next) => {
    if (!req.user) return res.status(401).json({ detail: 'Authentication required' });
    if (!roles.includes(req.user.role)) {
      return res.status(403).json({ detail: 'Insufficient permissions' });
    }
    next();
  };
}

module.exports = { requireAuth, requireRole };
