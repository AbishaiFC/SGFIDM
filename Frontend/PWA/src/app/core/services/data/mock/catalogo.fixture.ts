/**
 * Fuente única de verdade para los productos mock que aparecen en varias vistas
 * (catálogo, detalle, inventario, POS y reportes). Evita divergence de nombres y
 * existencias entre pantallas (hallazgo P2-5 de la auditoría 2026-11-30).
 */
export interface ProductoMock {
  codigo: string;
  nombre: string;
  categoria: string;
  codigoBarras: string;
  existencias: number;
  minimo: number;
  estado: 'Con stock' | 'Bajo stock' | 'Agotado' | 'Sin alerta';
}

export const CATALOGO_MOCK: readonly ProductoMock[] = [
  {
    codigo: 'PROD-018',
    nombre: 'Café de altura',
    categoria: 'Café y té',
    codigoBarras: '7501031310012',
    existencias: 18,
    minimo: 5,
    estado: 'Con stock',
  },
  {
    codigo: 'PROD-019',
    nombre: 'Grano de café',
    categoria: 'Café y té',
    codigoBarras: '7501031310013',
    existencias: 3,
    minimo: 8,
    estado: 'Bajo stock',
  },
  {
    codigo: 'PROD-022',
    nombre: 'Taza térmica',
    categoria: 'Accesorios',
    codigoBarras: '7501031310044',
    existencias: 0,
    minimo: 2,
    estado: 'Agotado',
  },
  {
    codigo: 'PROD-031',
    nombre: 'Pan artesanal',
    categoria: 'Panadería',
    codigoBarras: '7501031310043',
    existencias: 2,
    minimo: 8,
    estado: 'Bajo stock',
  },
  {
    codigo: 'PROD-067',
    nombre: 'Cold brew 1 L',
    categoria: 'Bebidas',
    codigoBarras: '7501031310067',
    existencias: 4,
    minimo: 12,
    estado: 'Agotado',
  },
];

/** Devuelve el producto canónico o un genérico para códigos no registrados. */
export function productoMock(codigo: string): ProductoMock {
  return (
    CATALOGO_MOCK.find((producto) => producto.codigo === codigo) ?? {
      codigo,
      nombre: codigo,
      categoria: 'General',
      codigoBarras: '—',
      existencias: 0,
      minimo: 0,
      estado: 'Sin alerta',
    }
  );
}

/** Etiqueta única «Nombre · CODIGO» usada por listados y movimientos. */
export function etiquetaProductoMock(codigo: string): string {
  const producto = productoMock(codigo);
  return `${producto.nombre} · ${producto.codigo}`;
}
