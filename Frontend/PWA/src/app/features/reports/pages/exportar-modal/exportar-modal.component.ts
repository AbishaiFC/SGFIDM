import { SgfidmIconComponent } from './../../../../shared/components/atoms/icon/sgfidm-icon.component';
import { SgfidmIconButtonComponent } from '../../../../shared/components/atoms/icon-button/sgfidm-icon-button.component';
import { SgfidmSelectComponent } from '../../../../shared/components/molecules/select/sgfidm-select.component';
import { Component, computed, input, output, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';
import { SgfidmSwitchComponent } from '../../../../shared/components/atoms/switch/sgfidm-switch.component';
import { descargarExportacion } from './exportar.utils';

export interface ExportacionSolicitud {
  reporte: string;
  formato: string;
  separador: string;
  incluirTotales: string;
  detail: string;
  filas: number;
}

/**
 * REP-07 — Modal de exportación compartido por REP-02..REP-05.
 * Canon Figma 1045:140301. Límite de 50,000 filas; reports.export requerido.
 *
 * REP-07 genera el archivo CSV/XLS localmente; el registro en REP-06 es local
 * hasta que exista backend (AGENTS.md).
 */
@Component({
  standalone: true,
  imports: [SgfidmIconComponent, FormsModule, SgfidmButtonComponent, SgfidmIconButtonComponent, SgfidmSwitchComponent, SgfidmSelectComponent],
  selector: 'sgfidm-exportar-modal',
  templateUrl: './exportar-modal.component.html',
  styleUrl: './exportar-modal.component.scss',
})
export class ExportarModalComponent {
  reporte = input('Reporte de ventas');
  code = input('REP-02');
  periodo = input('1 oct – 31 oct 2025');
  filters = input('Método: Efectivo · status: Todas');
  filas = input(1284);

  readonly cancelar = output<void>();
  readonly exportar = output<ExportacionSolicitud>();

  readonly formato = signal<'Excel (XLSX)' | 'CSV'>('Excel (XLSX)');
  readonly separador = signal('Coma');
  readonly incluirTotales = signal('Sí');
  readonly separadores = ['Coma', 'Punto y coma'];
  readonly opcionesSiNo = ['Sí', 'No'];
  readonly incluirOpciones = ['Ambos (indicadores + detail)', 'Solo indicadores', 'Solo detail (tabla)'];
  readonly detail = signal('Ambos (indicadores + detail)');
  readonly contextHeader = signal(true);
  readonly maxFilas = 50000;

  readonly excedeLimite = computed(() => this.filas() > this.maxFilas);

  confirmar(): void {
    if (this.excedeLimite()) {
      return;
    }
    const solicitud: ExportacionSolicitud = {
      reporte: this.reporte(),
      formato: this.formato(),
      separador: this.separador(),
      incluirTotales: this.incluirTotales(),
      detail: this.detail(),
      filas: this.filas(),
    };
    descargarExportacion(solicitud);
    this.exportar.emit(solicitud);
  }
}
