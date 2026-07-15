require('dotenv').config();
const migrate = require('./migrate');
const seed = require('./seed-fn');
const { SEED_USERS, SEED_PASSWORD } = require('./seed-fn');

migrate();
seed();

console.log('\n=== DEL Seed Complete ===');
console.log('Shared seed password:', SEED_PASSWORD);
console.log('');
console.log('Seeded accounts:');
for (const u of SEED_USERS) {
  console.log(`  ${u.role.padEnd(12)} ${u.email.padEnd(28)} uid: ${u.uid}`);
}
console.log('========================\n');
