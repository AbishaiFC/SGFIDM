import { inject } from '@angular/core';
import { CanActivateFn, Router } from '@angular/router';

/**
 * El selector de sucursal no existe en modo Solo: la negociación opera con una
 * única sucursal implícita (SUC-001). Evita que la URL directa muestre sucursales
 * que el modo no contempla (hallazgo P0-2 de la auditoría 2026-11-30).
 */
export const soloModeGuard: CanActivateFn = () => {
  const router = inject(Router);
  let modo = 'solo';
  try {
    modo = JSON.parse(localStorage.getItem('sgfidm-negocio') || '{}').modo || 'solo';
  } catch {
    // Sin almacenamiento: se aplica el modo más restrictivo.
  }

  return modo === 'solo' ? router.createUrlTree(['/dashboard/configuracion']) : true;
};
