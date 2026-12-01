/**
 * Time filtering utilities for reports.
 *
 * Views work with dates in `DD mon` format (e.g. `31 oct`).
 * Instead of assuming a fixed day, we calculate the reference from the
 * collection itself: this way the "Last 7 days" filter stays correct
 * when mock data changes or real backend data arrives.
 */

const MESES: Record<string, number> = {
  ene: 1, feb: 2, mar: 3, abr: 4, may: 5, jun: 6,
  jul: 7, ago: 8, sep: 9, oct: 10, nov: 11, dic: 12,
};

// Accumulated days until the start of each month (non-leap year).
const DIAS_ACUMULADOS = [0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334];

/** Converts `DD mon` to day of year, comparable even when crossing months. */
export function claveFecha(fecha: string): number | null {
  const coincidencia = fecha.trim().match(/^(\d{1,2})\s+([a-z]+)/i);
  if (!coincidencia) {
    return null;
  }
  const mes = MESES[coincidencia[2].toLowerCase()];
  if (!mes) {
    return null;
  }
  return DIAS_ACUMULADOS[mes - 1] + Number(coincidencia[1]);
}

/** `true` when the date is within 7 days of the most recent one. */
export function enUltimos7Dias(fecha: string, fechas: string[]): boolean {
  const valor = claveFecha(fecha);
  const referencia = Math.max(
    ...fechas.map(claveFecha).filter((clave): clave is number => clave !== null),
  );
  return valor !== null && Number.isFinite(referencia) && referencia - valor <= 7;
}
