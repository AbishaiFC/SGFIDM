import { Component, input, output } from '@angular/core';
import { CommonModule } from '@angular/common';
import { SgfidmButtonComponent } from '../../atoms/button/sgfidm-button.component';

/** DTO de un filter del encabezado de reporte (P8). */
export interface P8FilterDto {
  key: string;
  label: string;
  value: string;
}

/**
 * SgfidmP8EncabezadoReporte — Patrón P8 Encabezado de reporte (T20) del Design System SGFIDM.
 *
 * T20 Encabezado de reporte: Periodo · branch · filters · date/hora · User · moneda
 * — visible y exportado.
 *
 * Uso:
 *   <sgfidm-p8-encabezado-reporte
 *     title="Historial de movimientos"
 *     periodo="2026-11-01 a 2026-11-24"
 *     branch="Principal"
 *     [filters]="filters"
 *     User="AbishaiFC"
 *     moneda="MXN"
 *     (export)="onExport()"
 *   />
 */
@Component({
  selector: 'sgfidm-p8-encabezado-reporte',
  standalone: true,
  imports: [CommonModule, SgfidmButtonComponent],
  templateUrl: './sgfidm-p8-report-header.component.html',
  styleUrl: './sgfidm-p8-report-header.component.scss',
})
export class SgfidmP8EncabezadoReporteComponent {
  /** Título del reporte. */
  title = input.required<string>();

  /** filter de periodo del reporte. */
  periodo = input('');

  /** filter de branch del reporte. */
  branch = input('');

  /** filters adicionales (listado de pares clave-etiqueta). */
  filters = input<P8FilterDto[]>([]);

  /** User generador del reporte. */
  User = input('');

  /** Moneda del reporte. */
  moneda = input('');

  /** Emite al exportar el reporte (encabezado visible y exportado). */
  export = output<void>();

  onExport(): void {
    this.export.emit();
  }
}

