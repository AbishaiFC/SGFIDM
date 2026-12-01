export const environment = {
  production: false,
  // Data layer: MOCK active by default. Change to false to consume real API.
  useMockData: true,
  apiBaseUrl: 'http://localhost:3000/api',
  // PWA configuration
  pwaEnabled: true,
  // Security
  sessionInactivityMinutes: 15, // B9/B10: 15 min default, 45 configurable
  pinLength: 6, // AUTH-15: 6 digits
  maxFailedAttempts: 5, // C4: 5 failed attempts
  // Business mode
  defaultBusinessMode: 'independiente',
  // Stable identifiers
  implicitBranchCode: 'SUC-001', // E10: implicit branch
};
