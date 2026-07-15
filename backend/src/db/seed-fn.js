const bcrypt = require('bcryptjs');
const { v4: uuidv4 } = require('uuid');
const db = require('./index');
const { provisionUser, sendMessage } = require('../lib/cometchat');

const SEED_PASSWORD = 'Del@seed2026!';  // pipeline-canonical e2e password (<Slug>@seed2026!) — the e2e logs in with this

const SEED_USERS = [
  { uid: 'del-adm-001', name: 'Priya Admins',   email: 'admin@del.io',    role: 'admin' },
  { uid: 'del-dsp-001', name: 'Omar Dispatch',   email: 'dispatch@del.io', role: 'dispatcher' },
  { uid: 'del-cur-001', name: 'Lena Courier',    email: 'courier@del.io',  role: 'courier' },
  { uid: 'del-cus-001', name: 'Sam Customer',    email: 'customer@del.io', role: 'customer' },
  { uid: 'del-smk-001', name: 'Smoke User',      email: 'smoke@del.io',    role: 'smoke' },
];

// Chat/call is mapped to the DEMO ACCOUNTS themselves — a few seeded conversations BETWEEN them so any
// demo login (admin/dispatcher/courier/customer) lands on real chats it can open, message, and voice/video
// call. (The web chat lists only EXISTING conversations, so with no seed the demo accounts saw an empty
// screen; the old chat-a/chat-b scaffold — separate non-demo users — was removed. [from, to, text].)
const DEMO_CONVERSATIONS = [
  ['del-cur-001', 'del-cus-001', "Hi Sam! I'm Lena, your courier for the laptop delivery — on my way, ETA ~30 min. 🚚"],
  ['del-cus-001', 'del-cur-001', "Thanks Lena! I'll be home — please ring the doorbell."],
  ['del-dsp-001', 'del-cus-001', "Hello Sam, this is Omar from dispatch. Your order is out for delivery today."],
  ['del-dsp-001', 'del-cur-001', "Lena, please prioritize the laptop delivery to 456 Home Ave — customer is waiting."],
  ['del-adm-001', 'del-dsp-001', "Omar, great work keeping the on-time rate above 95% this week. 👏"],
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

  // Seed several parcels for the DEMO CUSTOMER (del-cus-001 "Sam Customer") across statuses. All demo data
  // (parcels AND chats) belongs to the demo accounts only, and the app should show more than one delivery.
  const today = new Date().toISOString().slice(0, 10).replace(/-/g, '');
  const daysFromNow = (d) => new Date(Date.now() + d * 864e5).toISOString();
  const HOME = '456 Home Ave, Chicago IL 60614';
  const PARCELS = [
    { n: '001', status: 'out_for_delivery', courier: 'del-cur-001', desc: 'Electronics package — laptop',  val: '999.00', from: '123 Warehouse Rd, Chicago IL 60601',      eta: 1 },
    { n: '002', status: 'in_transit',       courier: 'del-cur-001', desc: 'Kitchen appliance — blender',    val: '89.50',  from: '77 Depot St, Chicago IL 60607',          eta: 3 },
    { n: '003', status: 'assigned',         courier: 'del-cur-001', desc: 'Books — 3 hardcover novels',     val: '54.00',  from: '210 Fulfillment Blvd, Chicago IL 60612', eta: 4 },
    { n: '004', status: 'pending',          courier: null,          desc: 'Apparel — winter jacket',        val: '149.99', from: '88 Sorting Center Dr, Chicago IL 60609', eta: 5 },
    { n: '005', status: 'delivered',        courier: 'del-cur-001', desc: 'Home decor — table lamp',        val: '64.00',  from: '123 Warehouse Rd, Chicago IL 60601',      eta: -1 },
  ];

  const insertParcel = db.prepare(`
    INSERT INTO parcels
      (id, tracking_number, customer_uid, courier_uid, dispatcher_uid, status,
       description, declared_value, pickup_address, delivery_address, estimated_delivery, delivered_at, created_at)
    VALUES (?, ?, 'del-cus-001', ?, 'del-dsp-001', ?, ?, ?, ?, ?, ?, ?, strftime('%Y-%m-%dT%H:%M:%SZ','now'))
  `);
  const insertEvent = db.prepare(`
    INSERT INTO parcel_events (id, parcel_id, actor_uid, event_type, note, occurred_at)
    VALUES (?, ?, ?, ?, ?, strftime('%Y-%m-%dT%H:%M:%SZ','now'))
  `);
  const seedParcels = db.transaction(() => {
    for (const p of PARCELS) {
      const trackingNum = `DEL-${today}-${p.n}`;
      if (db.prepare('SELECT id FROM parcels WHERE tracking_number = ?').get(trackingNum)) continue;
      const parcelId = uuidv4();
      const delivered = p.status === 'delivered' ? daysFromNow(-1) : null;
      insertParcel.run(parcelId, trackingNum, p.courier, p.status, p.desc, p.val, p.from, HOME, daysFromNow(p.eta), delivered);
      insertEvent.run(uuidv4(), parcelId, 'del-dsp-001', 'created', null);
      if (p.courier) insertEvent.run(uuidv4(), parcelId, 'del-dsp-001', 'assigned', 'Assigned to Lena Courier');
      if (['in_transit', 'out_for_delivery', 'delivered'].includes(p.status)) {
        insertEvent.run(uuidv4(), parcelId, 'del-cur-001', 'picked_up', 'Package picked up from warehouse');
      }
      if (p.status === 'delivered') insertEvent.run(uuidv4(), parcelId, 'del-cur-001', 'delivered', 'Delivered to recipient');
    }
  });
  seedParcels();
}

async function seedCometChatUsers() {
  for (const u of SEED_USERS) {
    await provisionUser(u.uid, u.name, u.role, null);
  }
}

let ccConvSeeded = false;
// Seed real conversations between the demo accounts (run AFTER seedCometChatUsers so both parties exist).
async function seedCometChatConversations() {
  if (ccConvSeeded) return;
  ccConvSeeded = true;
  for (const [from, to, text] of DEMO_CONVERSATIONS) {
    await sendMessage(from, to, text);
  }
}

module.exports = seed;
module.exports.SEED_USERS = SEED_USERS;
module.exports.SEED_PASSWORD = SEED_PASSWORD;
module.exports.seedCometChatUsers = seedCometChatUsers;
module.exports.seedCometChatConversations = seedCometChatConversations;
