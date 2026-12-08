import { Component, inject, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';
import { SgfidmSelectComponent } from '../../../../shared/components/molecules/select/sgfidm-select.component';
import { SgfidmSwitchComponent } from '../../../../shared/components/atoms/switch/sgfidm-switch.component';
import {
  ExportarModalComponent,
  ExportacionSolicitud,
} from '../exportar-modal/exportar-modal.component';
import { registrarExportacion } from '../exportar-modal/exportar.utils';

/**
 * REP-06 — Reportes: Exportaciones (historial y configuración), mode Solo.
 * Canon Figma 1045:139955. Solo metadata: los archivos no se almacenan (spec §12.2).
 *
 * REP-07 descarga CSV/XLS local y registra los metadata aquí; el almacenamiento
 * remoto queda para cuando exista backend.
 */
@Component({
  standalone: true,
  imports: [
    FormsModule,
    SgfidmPanelCardComponent,
    SgfidmButtonComponent,
    SgfidmSwitchComponent,
    SgfidmSelectComponent,
    ExportarModalComponent,
  ],
  selector: 'sgfidm-exportaciones',
  templateUrl: './exports.component.html',
  styleUrl: './exports.component.scss',
})
export class ExportacionesComponent {
  private readonly router = inject(Router);

  readonly formato = signal('Excel');
  readonly separador = signal('Coma');
  readonly formatos = ['Excel', 'CSV'];
  readonly separadores = ['Coma', 'Punto y coma'];
  readonly siempreActivo = signal(true);
  readonly guardado = signal(false);
  readonly regenerando = signal<string | null>(null);

  readonly exportaciones = [
    { id: 'EXP-014', description: 'Ventas · Oct · Centro · Efectivo', date: '05 nov', reporte: 'Ventas', formato: 'XLSX', status: 'COMPLETADA' },
    { id: 'EXP-013', description: 'Inventario · Oct · Todas · Activos', date: '04 nov', reporte: 'Inventario', formato: 'CSV', status: 'COMPLETADA' },
    { id: 'EXP-012', description: 'Finanzas · Oct · Todas · Todos', date: '02 nov', reporte: 'Finanzas', formato: 'XLSX', status: 'FALLIDA' },
    { id: 'EXP-011', description: 'cash · Sep · Centro', date: '28 oct', reporte: 'cash', formato: 'CSV', status: 'COMPLETADA' },
    { id: 'EXP-010', description: 'Ventas · Sep · Centro · Tarjeta', date: '21 oct', reporte: 'Ventas', formato: 'XLSX', status: 'EXPIRADA' },
  ];

  guardar(): void {
    this.guardado.set(true);
  }

  regenerar(id: string): void {
    this.regenerando.set(id);
  }

  cerrarExportar(): void {
    this.regenerando.set(null);
  }

  confirmarExportar(solicitud: ExportacionSolicitud): void {
    registrarExportacion(solicitud);
    this.regenerando.set(null);
  }

  volver(): void {
    this.router.navigate(['/reports']);
  }
}


