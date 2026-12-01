import { Component, input, output } from '@angular/core';
import { CommonModule } from '@angular/common';
import { SgfidmButtonComponent } from '../../../atoms/button/sgfidm-button.component';

/** DTO of a report header filter (P8). */
export interface P8FilterDto {
  key: string;
  label: string;
  value: string;
}

/**
 * SgfidmP8EncabezadoReporte — P8 Report Header pattern (T20) of the SGFIDM Design System.
 *
 * T20 Report Header: Period · branch · filters · date/time · user · currency
 * — visible and exported.
 *
 * Usage:
 *   <sgfidm-p8-encabezado-reporte
 *     title="Historial de movimientos"
 *     periodo="2026-11-01 a 2026-11-24"
 *     sucursal="Principal"
 *     [filters]="filters"
 *     usuario="AbishaiFC"
 *     moneda="MXN"
 *     (export)="onExport()"
 *   />
 */
@Component({
  selector: 'sgfidm-p8-encabezado-reporte',
  standalone: true,
  imports: [CommonModule, SgfidmButtonComponent],
  templateUrl: './sgfidm-p8-encabezado-reporte.component.html',
  styleUrl: './sgfidm-p8-encabezado-reporte.component.scss',
})
export class SgfidmP8EncabezadoReporteComponent {
  /** Report title. */
  title = input.required<string>();

  /** Report period filter. */
  periodo = input('');

  /** Report branch filter. */
  sucursal = input('');

  /** Additional filters (list of key-label pairs). */
  filters = input<P8FilterDto[]>([]);

  /** Report generating user. */
  usuario = input('');

  /** Report currency. */
  moneda = input('');

  /** Emits when exporting the report (visible and exported header). */
  export = output<void>();

  onExport(): void {
    this.export.emit();
  }
}
