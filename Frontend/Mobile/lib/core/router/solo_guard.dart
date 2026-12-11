// Ticket FL-F3-03 — Guards de modo Solo.
// Refs: Docs/01-Specs/Specs_v2.3.md §1.6; PWA: dashboard.guards.ts.

/// Rutas no disponibles en modo Solo que se redirigen.
const Set<String> soloUnavailableRoutes = {
  '/dashboard/select-branch',
  '/employees',
  '/branches',
  '/inventory',
};

/// Guard para modo Solo: retorna la ruta de redirección o null si está permitida.
String? soloGuard(String location) {
  if (soloUnavailableRoutes.contains(location)) {
    return '/home';
  }
  return null;
}
