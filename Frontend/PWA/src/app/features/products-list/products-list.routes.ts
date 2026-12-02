import { Routes } from '@angular/router';

/** Módulo 04 — Productos. Solo se registra PROD-02 (modo Solo). */
export const productsListRoutes: Routes = [
  {
    path: '',
    loadComponent: () =>
      import('./pages/products-list/products-list.component').then((m) => m.ProductosComponent),
  },
  {
    path: 'registrar',
    loadComponent: () =>
      import('./pages/register-product/register-product.component').then(
        (m) => m.RegistrarProductoComponent,
      ),
  },
  {
    path: 'categorias',
    loadComponent: () =>
      import('./pages/categories/categories.component').then((m) => m.CategoriasComponent),
  },
  {
    path: 'categorias/nueva',
    loadComponent: () =>
      import('./pages/new-category/new-category.component').then(
        (m) => m.NuevaCategoriaComponent,
      ),
  },
  {
    path: ':codigo/editar',
    loadComponent: () =>
      import('./pages/edit-product/edit-product.component').then(
        (m) => m.EditarProductoComponent,
      ),
  },
  {
    path: ':codigo',
    loadComponent: () =>
      import('./pages/product-detail/product-detail.component').then(
        (m) => m.DetalleProductoComponent,
      ),
  },
];


