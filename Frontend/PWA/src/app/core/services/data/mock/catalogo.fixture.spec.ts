import { CATALOGO_MOCK, etiquetaProductoMock, productoMock } from './catalogo.fixture';

describe('Catálogo mock (fuente única)', () => {
  it('debe exponer los códigos canónicos compartidos por catálogo, inventario y POS', () => {
    expect(CATALOGO_MOCK.map((p) => p.codigo)).toEqual([
      'PROD-018',
      'PROD-019',
      'PROD-022',
      'PROD-031',
      'PROD-067',
    ]);
  });

  it('debe dar la misma existencia para PROD-018 en todas las vistas', () => {
    const cafe = productoMock('PROD-018');
    expect(cafe.existencias).toBe(18);
    expect(cafe.nombre).toBe('Café de altura');
  });

  it('debe marcar PROD-022 como agotado', () => {
    expect(productoMock('PROD-022').estado).toBe('Agotado');
    expect(productoMock('PROD-022').existencias).toBe(0);
  });

  it('debe evitar los sufijos divergentes en los nombres de reportes', () => {
    expect(productoMock('PROD-019').nombre).toBe('Grano de café');
    expect(productoMock('PROD-067').nombre).toBe('Cold brew 1 L');
    expect(etiquetaProductoMock('PROD-018')).toBe('Café de altura · PROD-018');
  });

  it('debe devolver un genérico para códigos desconocidos', () => {
    expect(productoMock('PROD-999').nombre).toBe('PROD-999');
  });
});
