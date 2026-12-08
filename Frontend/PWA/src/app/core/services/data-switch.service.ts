import { type Provider } from '@angular/core';
import { proveerRepositorios } from '../data/providers';

/**
 * @deprecated Este archivo era código muerto: ambas ramas devolvían el mismo
 * repositorio mock. Se conserva solo como fachada de compatibilidad.
 * La fuente de verdad de los proveedores es `core/data/providers.ts`.
 */
export function proveerProductos(): Provider[] {
  return proveerRepositorios();
}

/** @deprecated Usar `proveerRepositorios()`. */
export function proveerAuth(): Provider[] {
  return proveerRepositorios();
}
