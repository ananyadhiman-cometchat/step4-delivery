require('dotenv').config();
const app = require('./app');

const PORT = process.env.PORT || 4000;

app.listen(PORT, () => {
  console.log(`[del-backend] listening on http://localhost:${PORT}`);
  console.log(`[del-backend] health: http://localhost:${PORT}/api/health`);
  console.log(`[del-backend] seed accounts: admin@del.io / dispatch@del.io / courier@del.io / customer@del.io  (password: Seed1234!)`);
});
