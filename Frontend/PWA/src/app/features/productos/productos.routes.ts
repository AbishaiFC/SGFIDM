import { Routes } from '@angular/router';

/** Módulo 04 — Productos. Solo se registra PROD-02 (modo Solo). */
export const productosRoutes: Routes = [
  {
    path: '',
    loadComponent: () =>
      import('./pages/productos/productos.component').then((m) => m.ProductosComponent),
  },
  {
    path: 'registrar',
    loadComponent: () =>
      import('./pages/registrar-producto/registrar-producto.component').then(
        (m) => m.RegistrarProductoComponent,
      ),
  },
  {
    path: 'categorias',
    loadComponent: () =>
      import('./pages/categorias/categorias.component').then((m) => m.CategoriasComponent),
  },
  {
    path: 'categorias/nueva',
    loadComponent: () =>
      import('./pages/nueva-categoria/nueva-categoria.component').then(
        (m) => m.NuevaCategoriaComponent,
      ),
  },
  {
    path: ':codigo/editar',
    loadComponent: () =>
      import('./pages/editar-producto/editar-producto.component').then(
        (m) => m.EditarProductoComponent,
      ),
  },
  {
    path: ':codigo',
    loadComponent: () =>
      import('./pages/detalle-producto/detalle-producto.component').then(
        (m) => m.DetalleProductoComponent,
      ),
  },
];
