import { ExportacionSolicitud } from './exportar-modal.component';

/**
 * REP-07 — Generates and downloads the export file.
 * CSV uses the chosen separator; Excel generates an HTML-compatible table that
 * opens directly in Excel (no XLSX library dependency).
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
    // Environments without download (tests/SSR): the request was already registered.
  }
}

/** Registers export metadata for REP-06 (without storing files). */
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
    // No storage: export stays in memory only.
  }
}
