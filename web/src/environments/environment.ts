export const environment = {
  production: false,
  apiUrl: '',
  enableDemoLogins: true,
  demoAccounts: [
    { role: 'admin',      label: 'Admin',      email: 'admin@del.io',    password: 'Seed1234!' },
    { role: 'dispatcher', label: 'Dispatcher', email: 'dispatch@del.io', password: 'Seed1234!' },
    { role: 'courier',    label: 'Courier',    email: 'courier@del.io',  password: 'Seed1234!' },
    { role: 'customer',   label: 'Customer',   email: 'customer@del.io', password: 'Seed1234!' },
  ],
  cometchat: {
    appId: '168092550e16310fb',
    region: 'us',
  },
};
