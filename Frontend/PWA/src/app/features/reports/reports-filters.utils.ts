/**
 * Utilidades de filtrado temporal para los reportes.
 *
 * Las vistas trabajan con fechas en formato `DD mon` (p. ej. `31 oct`).
 * En vez de asumir un día fijo, calculamos la referencia a partir de la
 * propia colección: así el filtro "Últimos 7 días" sigue siendo correcto
 * cuando cambien los datos mock o lleguen datos reales del backend.
 */

const MESES: Record<string, number> = {
  ene: 1, feb: 2, mar: 3, abr: 4, may: 5, jun: 6,
  jul: 7, ago: 8, sep: 9, oct: 10, nov: 11, dic: 12,
};

// Días acumulados hasta el inicio de cada mes (año no bisiesto).
const DIAS_ACUMULADOS = [0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334];

/** Convierte `DD mon` a día del año, comparable aunque cruce de mes. */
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

/** `true` cuando la fecha está dentro de los 7 días de la más reciente. */
export function enUltimos7Dias(fecha: string, fechas: string[]): boolean {
  const valor = claveFecha(fecha);
  const referencia = Math.max(
    ...fechas.map(claveFecha).filter((clave): clave is number => clave !== null),
  );
  return valor !== null && Number.isFinite(referencia) && referencia - valor <= 7;
}
