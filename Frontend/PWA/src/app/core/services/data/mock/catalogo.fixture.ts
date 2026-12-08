/**
 * Fuente única de verdade para los productos mock que aparecen en varias vistas
 * (catálogo, detail, inventario, POS y reports). Evita divergence de names y
 * existencias entre pantallas (hallazgo P2-5 de la auditoría 2026-11-30).
 */
export interface ProductoMock {
  code: string;
  name: string;
  categoria: string;
  codeBarras: string;
  existencias: number;
  minimo: number;
  status: 'Con stock' | 'Bajo stock' | 'Agotado' | 'Sin alerta';
}

export const CATALOGO_MOCK: readonly ProductoMock[] = [
  {
    code: 'PROD-018',
    name: 'Café de altura',
    categoria: 'Café y té',
    codeBarras: '7501031310012',
    existencias: 18,
    minimo: 5,
    status: 'Con stock',
  },
  {
    code: 'PROD-019',
    name: 'Grano de café',
    categoria: 'Café y té',
    codeBarras: '7501031310013',
    existencias: 3,
    minimo: 8,
    status: 'Bajo stock',
  },
  {
    code: 'PROD-022',
    name: 'Taza térmica',
    categoria: 'Accesorios',
    codeBarras: '7501031310044',
    existencias: 0,
    minimo: 2,
    status: 'Agotado',
  },
  {
    code: 'PROD-031',
    name: 'Pan artesanal',
    categoria: 'Panadería',
    codeBarras: '7501031310043',
    existencias: 2,
    minimo: 8,
    status: 'Bajo stock',
  },
  {
    code: 'PROD-067',
    name: 'Cold brew 1 L',
    categoria: 'Bebidas',
    codeBarras: '7501031310067',
    existencias: 4,
    minimo: 12,
    status: 'Agotado',
  },
];

/** Devuelve el producto canónico o un genérico para códigos no registrados. */
export function productoMock(code: string): ProductoMock {
  return (
    CATALOGO_MOCK.find((producto) => producto.code === code) ?? {
      code,
      name: code,
      categoria: 'General',
      codeBarras: '—',
      existencias: 0,
      minimo: 0,
      status: 'Sin alerta',
    }
  );
}

/** Etiqueta única «name · code» usada por listados y movimientos. */
export function etiquetaProductoMock(code: string): string {
  const producto = productoMock(code);
  return `${producto.name} · ${producto.code}`;
}
