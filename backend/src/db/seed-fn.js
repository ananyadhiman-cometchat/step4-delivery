const bcrypt = require('bcryptjs');
const { v4: uuidv4 } = require('uuid');
const db = require('./index');

const SEED_PASSWORD = 'Seed1234!';

const SEED_USERS = [
  { uid: 'del-adm-001', name: 'Priya Admins',   email: 'admin@del.io',    role: 'admin' },
  { uid: 'del-dsp-001', name: 'Omar Dispatch',   email: 'dispatch@del.io', role: 'dispatcher' },
  { uid: 'del-cur-001', name: 'Lena Courier',    email: 'courier@del.io',  role: 'courier' },
  { uid: 'del-cus-001', name: 'Sam Customer',    email: 'customer@del.io', role: 'customer' },
  { uid: 'del-smk-001', name: 'Smoke User',      email: 'smoke@del.io',    role: 'smoke' },
  { uid: 'del-cha-001', name: 'Chat User A',     email: 'chat-a@del.io',   role: 'customer' },
  { uid: 'del-chb-001', name: 'Chat User B',     email: 'chat-b@del.io',   role: 'customer' },
];

let seeded = false;

function seed() {
  if (seeded) return;
  seeded = true;

  const hash = bcrypt.hashSync(SEED_PASSWORD, 10);

  const insertUser = db.prepare(`
    INSERT OR IGNORE INTO users (uid, name, email, password_hash, role, status, created_at)
    VALUES (@uid, @name, @email, @password_hash, @role, 'active', strftime('%Y-%m-%dT%H:%M:%SZ','now'))
  `);

  const doSeed = db.transaction(() => {
    for (const u of SEED_USERS) {
      insertUser.run({ ...u, password_hash: hash });
    }
  });
  doSeed();

  // Seed parcel between chat-a and chat-b
  const today = new Date().toISOString().slice(0, 10).replace(/-/g, '');
  const trackingNum = `DEL-${today}-001`;
  const parcelExists = db.prepare('SELECT id FROM parcels WHERE tracking_number = ?').get(trackingNum);

  if (!parcelExists) {
    const parcelId = uuidv4();
    const eta = new Date(Date.now() + 2 * 24 * 60 * 60 * 1000).toISOString();

    db.prepare(`
      INSERT INTO parcels
        (id, tracking_number, customer_uid, courier_uid, dispatcher_uid, status,
         description, declared_value, pickup_address, delivery_address,
         estimated_delivery, created_at)
      VALUES
        (?, ?, 'del-cha-001', 'del-cur-001', 'del-dsp-001', 'in_transit',
         'Electronics package — laptop', '999.00',
         '123 Warehouse Rd, Chicago IL 60601',
         '456 Home Ave, Chicago IL 60614',
         ?, strftime('%Y-%m-%dT%H:%M:%SZ','now'))
    `).run(parcelId, trackingNum, eta);

    const insertEvent = db.prepare(`
      INSERT INTO parcel_events (id, parcel_id, actor_uid, event_type, note, occurred_at)
      VALUES (?, ?, ?, ?, ?, strftime('%Y-%m-%dT%H:%M:%SZ','now'))
    `);
    insertEvent.run(uuidv4(), parcelId, 'del-dsp-001', 'created', null);
    insertEvent.run(uuidv4(), parcelId, 'del-dsp-001', 'assigned', 'Assigned to Lena Courier');
    insertEvent.run(uuidv4(), parcelId, 'del-cur-001', 'in_transit', 'Package picked up from warehouse');
  }
}

module.exports = seed;
module.exports.SEED_USERS = SEED_USERS;
module.exports.SEED_PASSWORD = SEED_PASSWORD;
