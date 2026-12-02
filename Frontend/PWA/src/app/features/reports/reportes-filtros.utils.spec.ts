import { claveFecha, enUltimos7Dias } from './reports-filters.utils';

describe('reportes-filtros.utils', () => {
  it('debe convertir fechas DD mon a claves comparables', () => {
    expect(claveFecha('31 oct')).toBe(304);
    expect(claveFecha('5 nov')).toBe(309);
    expect(claveFecha('')).toBeNull();
    expect(claveFecha('31 xyz')).toBeNull();
  });

  it('debe filtrar los 7 días respecto a la fecha más reciente de la colección', () => {
    const fechas = ['31 oct', '30 oct', '24 oct', '20 oct'];

    expect(enUltimos7Dias('31 oct', fechas)).toBe(true);
    expect(enUltimos7Dias('24 oct', fechas)).toBe(true);
    expect(enUltimos7Dias('20 oct', fechas)).toBe(false);
  });

  it('debe funcionar al cambiar de mes', () => {
    const fechas = ['1 nov', '31 oct', '25 oct'];

    expect(enUltimos7Dias('31 oct', fechas)).toBe(true);
    expect(enUltimos7Dias('25 oct', fechas)).toBe(true);
    expect(enUltimos7Dias('20 oct', fechas)).toBe(false);
  });
});

