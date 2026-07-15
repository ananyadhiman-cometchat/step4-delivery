require('dotenv').config();
const express = require('express');
const cors = require('cors');

const migrate = require('./db/migrate');
const seed = require('./db/seed-fn');

migrate();
seed();
seed.seedCometChatUsers()
  .then(() => seed.seedCometChatConversations())   // seed demo-account conversations after users exist
  .catch(err => console.error('[cometchat-seed]', err.message));

const app = express();

const allowedOrigins = (process.env.CORS_ORIGINS || '')
  .split(',')
  .map(s => s.trim())
  .filter(Boolean);

app.use(cors({
  origin: allowedOrigins.length > 0
    ? (origin, cb) => {
        if (!origin || allowedOrigins.includes(origin)) cb(null, true);
        else cb(new Error('Not allowed by CORS'));
      }
    : true,
  credentials: true,
}));

app.use(express.json());

app.use('/api/health',  require('./routes/health'));
app.use('/api/auth',    require('./routes/auth'));
app.use('/api/users',   require('./routes/users'));
app.use('/api/parcels', require('./routes/parcels'));
app.use('/api/routes',  require('./routes/routes'));

app.use((_req, res) => res.status(404).json({ detail: 'Not found' }));

app.use((err, _req, res, _next) => {
  console.error(err);
  res.status(500).json({ detail: err.message || 'Internal server error' });
});

module.exports = app;
