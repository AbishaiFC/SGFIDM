export const environment = {
  production: true,
  // Data layer: real API in production
  useMockData: false,
  apiBaseUrl: 'https://api.sgfidm.com/api',
  // PWA configuration
  pwaEnabled: true,
  // Security
  sessionInactivityMinutes: 15,
  pinLength: 6,
  maxFailedAttempts: 5,
  // Business mode
  defaultBusinessMode: 'independiente',
  // Stable identifiers
  implicitBranchCode: 'SUC-001',
};
