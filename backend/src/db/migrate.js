const db = require('./index');

function migrate() {
  db.exec(`
    CREATE TABLE IF NOT EXISTS users (
      uid          TEXT PRIMARY KEY,
      name         TEXT NOT NULL,
      email        TEXT UNIQUE NOT NULL,
      password_hash TEXT NOT NULL,
      role         TEXT NOT NULL CHECK(role IN ('admin','dispatcher','courier','customer','smoke')),
      avatar_url   TEXT,
      phone        TEXT,
      status       TEXT NOT NULL DEFAULT 'active' CHECK(status IN ('active','inactive','suspended')),
      created_at   TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%SZ','now'))
    );

    CREATE TABLE IF NOT EXISTS parcels (
      id                TEXT PRIMARY KEY,
      tracking_number   TEXT UNIQUE NOT NULL,
      customer_uid      TEXT NOT NULL REFERENCES users(uid),
      courier_uid       TEXT REFERENCES users(uid),
      dispatcher_uid    TEXT NOT NULL REFERENCES users(uid),
      status            TEXT NOT NULL DEFAULT 'pending'
                          CHECK(status IN ('pending','assigned','in_transit','out_for_delivery','delivered','failed')),
      description       TEXT NOT NULL,
      declared_value    TEXT NOT NULL,
      pickup_address    TEXT NOT NULL,
      delivery_address  TEXT NOT NULL,
      estimated_delivery TEXT NOT NULL,
      delivered_at      TEXT,
      created_at        TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%SZ','now'))
    );

    CREATE TABLE IF NOT EXISTS parcel_events (
      id          TEXT PRIMARY KEY,
      parcel_id   TEXT NOT NULL REFERENCES parcels(id),
      actor_uid   TEXT NOT NULL REFERENCES users(uid),
      event_type  TEXT NOT NULL CHECK(event_type IN (
                    'created','assigned','picked_up','in_transit',
                    'out_for_delivery','delivered','failed','note_added')),
      note        TEXT,
      occurred_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%SZ','now'))
    );

    CREATE TABLE IF NOT EXISTS routes (
      id             TEXT PRIMARY KEY,
      courier_uid    TEXT NOT NULL REFERENCES users(uid),
      date           TEXT NOT NULL,
      parcel_ids     TEXT NOT NULL DEFAULT '[]',
      status         TEXT NOT NULL DEFAULT 'planned'
                       CHECK(status IN ('planned','active','completed')),
      created_by_uid TEXT NOT NULL REFERENCES users(uid),
      created_at     TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%SZ','now'))
    );
  `);
}

module.exports = migrate;
