import { SgfidmIconComponent } from './../../../../shared/components/atoms/icon/sgfidm-icon.component';
import { Component, inject, signal } from '@angular/core';
import { productoMock } from '../../../../core/services/data/mock/catalogo.fixture';
import { Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmIndicatorCardComponent } from '../../../../shared/components/molecules/indicator-card/sgfidm-indicator-card.component';
import { SgfidmTabsComponent } from '../../../../shared/components/atoms/tabs/sgfidm-tabs.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';
import { SgfidmDialogComponent } from '../../../../shared/components/molecules/dialog/sgfidm-dialog.component';

interface Fila {
  date: string;
  field: string;
  anterior: string;
  nuevo: string;
  User: string;
}

interface Movimiento {
  date: string;
  type: string;
  detail: string;
  cantidad: string;
  saldo: string;
}

/**
 * PROD-03 — Productos: detail (5 pestañas), mode Solo.
 * Canon Figma 1045:136701 y variantes de pestañas, adaptado sin branch ni EMP.
 *
 * PROD-04 edición, PROD-06 archivado e INV-02 vínculo implementados.
 * ToDo: vínculos a REP-03 reporte de inventario.
 */
@Component({
  standalone: true,
  imports: [SgfidmIconComponent,
    SgfidmPanelCardComponent,
    SgfidmIndicatorCardComponent,
    SgfidmTabsComponent,
    SgfidmButtonComponent,
    SgfidmDialogComponent,
  ],
  selector: 'sgfidm-detail-producto',
  templateUrl: './product-detail.component.html',
  styleUrl: './product-detail.component.scss',
})
export class DetalleProductoComponent {
  private readonly router = inject(Router);

  readonly producto = productoMock('PROD-018');
  readonly code = this.producto.code;
  readonly name = this.producto.name;
  readonly barras = this.producto.codeBarras;
  readonly categoria = this.producto.categoria;

  readonly tabs = [
    'Información general',
    'Existencias',
    'Historial de precios y costos',
    'Márgenes',
    'Movimientos',
  ];
  readonly tab = signal('Información general');

  readonly indicadores = [
    { eyebrow: 'PRECIO BASE', value: '$185.00' },
    { eyebrow: 'COSTO', value: '$92.00' },
    { eyebrow: 'MARGEN BRUTO', value: '50.3%' },
    { eyebrow: 'EXISTENCIAS', value: String(this.producto.existencias) },
    { eyebrow: 'STOCK MÍNIMO', value: String(this.producto.minimo) },
  ];

  readonly data = [
    { etiqueta: 'name', valor: this.name },
    { etiqueta: 'CÓDIGO DE BARRAS', valor: this.barras },
    { etiqueta: 'CATEGORÍA', valor: this.categoria },
  ];
  readonly dataDerecha = [
    { etiqueta: 'UNIDAD DE MEDIDA', valor: 'Unidad' },
    { etiqueta: 'STOCK MÍNIMO', valor: String(this.producto.minimo) },
    { etiqueta: 'status', valor: 'Activo' },
  ];

  readonly historial: Fila[] = [
    { date: '12 nov 2026', field: 'Precio base', anterior: '$165.00', nuevo: '$185.00', User: 'Ana Martínez' },
    { date: '28 oct 2026', field: 'Costo', anterior: '$84.00', nuevo: '$92.00', User: 'Ana Martínez' },
    { date: '03 oct 2026', field: 'Precio base', anterior: '$150.00', nuevo: '$165.00', User: 'Ana Martínez' },
    { date: '19 sep 2026', field: 'Costo', anterior: '$78.50', nuevo: '$84.00', User: 'Ana Martínez' },
    { date: '29 ago 2026', field: 'Precio base', anterior: '$135.00', nuevo: '$150.00', User: 'Ana Martínez' },
  ];

  readonly movimientos: Movimiento[] = [
    { date: '12 nov 2026', type: 'Venta', detail: 'POS · ticket #0441', cantidad: '−2', saldo: '18' },
    { date: '08 nov 2026', type: 'Entrada', detail: 'Recepción de compra', cantidad: '+6', saldo: '20' },
    { date: '02 nov 2026', type: 'Venta', detail: 'POS · ticket #0428', cantidad: '−1', saldo: '14' },
    { date: '25 oct 2026', type: 'Venta', detail: 'POS · ticket #0410', cantidad: '−2', saldo: '15' },
    { date: '21 oct 2026', type: 'Ajuste', detail: 'Conteo físico · diferencia', cantidad: '−1', saldo: '17' },
  ];

  readonly margenes = [
    { etiqueta: 'Precio de venta', valor: '$185.00' },
    { etiqueta: 'Costo', valor: '− $92.00' },
    { etiqueta: 'Utilidad broute por unidad', valor: '$93.00' },
    { etiqueta: 'Margen bruto (sobre precio)', valor: '50.3%' },
    { etiqueta: 'Markup (sobre costo)', valor: '101.1%' },
    { etiqueta: `Utilidad broute en existencias (${this.producto.existencias} uds)`, valor: '$1,674.00' },
  ];

  readonly info = signal('');
  readonly confirmandoArchivar = signal(false);

  edit(): void {
    this.router.navigate(['/products', this.code, 'edit']);
  }

  archive(): void {
    this.confirmandoArchivar.set(true);
  }

  onArchivado(): void {
    this.confirmandoArchivar.set(false);
    this.info.set(`PROD-06: ${this.name} archivado. Puedes reactivarlo más adelante.`);
  }

  volver(): void {
    this.router.navigate(['/products']);
  }

  verInventario(): void {
    this.router.navigate(['/inventory']);
  }

  pendiente(id: string, name: string): void {
    this.info.set(`ToDo ${id}: «${name}» pendiente de implementar.`);
  }
}


