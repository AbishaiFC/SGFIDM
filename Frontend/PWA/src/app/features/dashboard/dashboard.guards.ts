import { inject } from '@angular/core';
import { CanActivateFn, Router } from '@angular/router';

/**
 * El selector de branch no existe en mode Solo: la negociación opera con una
 * única branch implícita (SUC-001). Evita que la URL directa muestre branches
 * que el mode no contempla (hallazgo P0-2 de la auditoría 2026-11-30).
 */
export const soloModeGuard: CanActivateFn = () => {
  const router = inject(Router);
  let mode = 'solo';
  try {
    mode = JSON.parse(localStorage.getItem('sgfidm-business') || '{}').mode || 'solo';
  } catch {
    // Sin almacenamiento: se aplica el mode más restrictivo.
  }

  return mode === 'solo' ? router.createUrlTree(['/dashboard/settings']) : true;
};

