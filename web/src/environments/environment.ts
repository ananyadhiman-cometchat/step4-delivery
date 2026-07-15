export const environment = {
  production: false,
  apiUrl: '',
  enableDemoLogins: true,
  demoAccounts: [
    { role: 'admin',      label: 'Admin',      email: 'admin@del.io',    password: 'Del@seed2026!' },
    { role: 'dispatcher', label: 'Dispatcher', email: 'dispatch@del.io', password: 'Del@seed2026!' },
    { role: 'courier',    label: 'Courier',    email: 'courier@del.io',  password: 'Del@seed2026!' },
    { role: 'customer',   label: 'Customer',   email: 'customer@del.io', password: 'Del@seed2026!' },
  ],
  cometchat: {
    appId: '168092550e16310fb',
    region: 'us',
  },
};
