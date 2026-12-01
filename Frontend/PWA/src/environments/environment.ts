// Default environment (development with mocks).
// To use real API, change the import in app.config.ts to environment.prod
export const environment = {
  production: false,
  useMockData: true,
  apiBaseUrl: 'http://localhost:3000/api',
  pwaEnabled: true,
  sessionInactivityMinutes: 15,
  pinLength: 6,
  maxFailedAttempts: 5,
  defaultBusinessMode: 'independiente',
  implicitBranchCode: 'SUC-001',
};
