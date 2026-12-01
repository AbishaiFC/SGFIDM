import { environment } from '../../../environments/environment';
import { ProductRepository } from './data/repositories/producto.repository';
import { ProductMockRepository } from './data/mock/producto.mock.repository';
import { AuthRepository } from './data/repositories/auth.repository';
import { AuthMockRepository } from './data/mock/auth.mock.repository';

/**
 * Proveedores de repositorios según environment.useMockData.
 * Se usan en app.config.ts. Cuando el backend esté listo, cambiar useClass aquí.
 */
export function provideProducts(): object {
  if (environment.useMockData) {
    return { provide: ProductRepository, useClass: ProductMockRepository };
  }
  return { provide: ProductRepository, useClass: ProductMockRepository };
}

export function provideAuth(): object {
  if (environment.useMockData) {
    return { provide: AuthRepository, useClass: AuthMockRepository };
  }
  return { provide: AuthRepository, useClass: AuthMockRepository };
}
