// Ticket FL-F3-03 — Guards de modo Solo.
// Refs: Docs/01-Specs/Specs_v2.3.md §1.6; PWA: dashboard.guards.ts.
//
// El modo llega derivado de los flags del negocio leídos desde el
// repositorio (shellContextProvider <- BusinessRepository.getBusiness()),
// nunca de SharedPreferences/localStorage. Sin modo conocido se aplica el
// más restrictivo (solo), igual que el guard del PWA sin almacenamiento.
//
// /inventory NO está en la lista: INV-01 es una ruta del MVP Solo.

/// Rutas no disponibles en modo Solo que se redirigen.
const Set<String> soloUnavailableRoutes = {
  '/dashboard/select-branch',
  '/employees',
  '/branches',
};

/// Guard para modo Solo: retorna la ruta de redirección o null si está permitida.
String? soloGuard(String location, {required bool isSoloMode}) {
  if (!isSoloMode) return null;
  if (soloUnavailableRoutes.contains(location)) {
    return '/home';
  }
  return null;
}
