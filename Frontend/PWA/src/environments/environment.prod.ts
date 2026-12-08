export const environment = {
  production: true,
  // Capa de data: API real en producción
  useMockData: false,
  apiBaseUrl: 'https://api.sgfidm.com/api',
  mockApiLatencyMs: 0,
  cacheEnabled: true,
  indexedDbName: 'sgfidm-pwa',
  indexedDbVersion: 1,
  // Configuración PWA
  pwaEnabled: true,
  // Seguridad
  sessionInactivityMinutes: 15,
  pinLength: 6,
  maxFailedAttempts: 5,
  // mode del business
  defaultBusinessMode: 'independiente',
  // Identificadores estables
  implicitBranchCode: 'SUC-001',
};
