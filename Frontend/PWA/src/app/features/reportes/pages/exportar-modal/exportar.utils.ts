import { ExportacionSolicitud } from './exportar-modal.component';

/**
 * REP-07 — Genera y descarga el archivo de la exportación.
 * CSV usa el separador elegido; Excel genera una tabla HTML compatible que
 * se abre directamente en Excel (no hay dependencia de librería XLSX).
 */
export function descargarExportacion(solicitud: ExportacionSolicitud): void {
  const columnas = ['reporte', 'formato', 'separador', 'filas', 'incluirTotales', 'detalle'];
  const valores = [
    solicitud.reporte,
    solicitud.formato,
    solicitud.separador,
    String(solicitud.filas),
    solicitud.incluirTotales,
    solicitud.detalle,
  ];

  const esExcel = solicitud.formato.includes('Excel');
  const separador = solicitud.separador === 'Punto y coma' ? ';' : ',';
  const contenido = esExcel
    ? `<table><tr>${columnas.map((c) => `<th>${c}</th>`).join('')}</tr><tr>${valores.map((v) => `<td>${v}</td>`).join('')}</tr></table>`
    : [columnas.join(separador), valores.join(separador)].join('\n');

  const mime = esExcel ? 'application/vnd.ms-excel' : 'text/csv;charset=utf-8';
  const extension = esExcel ? 'xls' : 'csv';

  try {
    const blob = new Blob([contenido], { type: mime });
    const url = URL.createObjectURL(blob);
    const enlace = document.createElement('a');
    enlace.href = url;
    enlace.download = `${solicitud.reporte.replace(/\s+/g, '-').toLowerCase()}.${extension}`;
    document.body.appendChild(enlace);
    enlace.click();
    enlace.remove();
    URL.revokeObjectURL(url);
  } catch {
    // Entornos sin descarga (tests/SSR): la solicitud ya quedó registrada.
  }
}

/** Registra los metadatos de la exportación para REP-06 (sin almacenar archivos). */
export function registrarExportacion(solicitud: ExportacionSolicitud): void {
  try {
    const historial = JSON.parse(localStorage.getItem('sgfidm-exportaciones') || '[]');
    localStorage.setItem(
      'sgfidm-exportaciones',
      JSON.stringify([
        ...historial,
        {
          id: `EXP-${String(historial.length + 15).padStart(3, '0')}`,
          reporte: solicitud.reporte,
          formato: solicitud.formato.includes('Excel') ? 'XLSX' : 'CSV',
          separador: solicitud.separador,
          filas: solicitud.filas,
          estado: 'COMPLETADA',
          fecha: new Date().toISOString(),
        },
      ]),
    );
  } catch {
    // Sin almacenamiento: la exportación queda solo en memoria.
  }
}
