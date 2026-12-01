import { SgfidmIconComponent } from './../../atoms/icon/sgfidm-icon.component';
import { Component, output, signal } from '@angular/core';
import { SgfidmPanelCardComponent } from '../../molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmIndicatorCardComponent } from '../../molecules/indicator-card/sgfidm-indicator-card.component';
import { SgfidmButtonComponent } from '../../atoms/button/sgfidm-button.component';
import { SgfidmSegmentedButtonComponent } from '../../molecules/segmented-button/sgfidm-segmented-button.component';

interface Row {
  title: string;
  detail: string;
  value: string;
  negative?: boolean;
  total?: boolean;
}

interface Category {
  name: string;
  amount: string;
  percentage: string;
  width: number;
}

/**
 * SgfidmFinanzasOrganism — Resumen financiero (FIN-01, Módulo 08) en modo Solo.
 * Canon adaptado del prototipo Figma 1045:120710 (Con Empleados): sin sucursal
 * ni filtros por EMP-XXX. Compone PanelCard, IndicatorCard y Button del DS.
 *
 * FIN-02..07 y FIN-09/10 están implementados como vistas del módulo.
 * ToDo: vinculación retroactiva de gastos no vinculados a caja.
 */
@Component({
  selector: 'sgfidm-finanzas-organism',
  standalone: true,
  imports: [SgfidmIconComponent, SgfidmPanelCardComponent, SgfidmIndicatorCardComponent, SgfidmButtonComponent, SgfidmSegmentedButtonComponent],
  templateUrl: './sgfidm-finanzas-organism.component.html',
  styleUrl: './sgfidm-finanzas-organism.component.scss',
})
export class SgfidmFinanzasOrganismComponent {
  readonly periods = ['Hoy', 'Semana', 'Este mes', 'Mes anterior'];
  readonly period = signal('Este mes');

  readonly indicators = [
    { eyebrow: 'INGRESOS TOTALES (VENTAS + EXTRAORD.)', value: '$128,450.00', delta: '↑ +12.4% vs mes anterior' },
    { eyebrow: 'GASTOS TOTALES DEL NEGOCIO', value: '$34,200.00', delta: '↓ -3.1% vs mes anterior' },
    { eyebrow: 'UTILIDAD NETA COMERCIAL', value: '$42,150.00', delta: 'Estimada · ↑ +8.5% (Margen: 32.8%)' },
    { eyebrow: 'FLUJO DE EFECTIVO NETO (CAJA)', value: '+$18,650.00', delta: 'Dinero físico neto en caja' },
  ];

  readonly commercial: Row[] = [
    { title: 'Ingresos por ventas (POS)', detail: 'Neto de cancelaciones y devoluciones', value: '$118,450.00' },
    { title: 'Ingresos manuales extraordinarios (ING)', detail: 'Venta de activos, préstamos recibidos', value: '+$10,000.00' },
    { title: 'Costo de mercancía vendida (CMV)', detail: 'Costo congelado de productos vendidos', value: '-$52,100.00', negative: true },
    { title: 'Utilidad bruta comercial', detail: 'Margen bruto: 59.4% (Ingresos − CMV)', value: '$76,350.00', total: true },
    { title: 'Gastos operativos del periodo (GAS)', detail: 'Salidas operativas del negocio', value: '-$34,200.00', negative: true },
  ];

  readonly cashFlow: Row[] = [
    { title: 'Entradas totales de efectivo en caja', detail: 'Ventas efvo ($58.2k) + Ingresos efvo ($4k) + Manuales caja ($2k)', value: '+$64,200.00' },
    { title: 'Salidas totales de efectivo en caja', detail: 'Gastos efvo ($38.3k) + Devoluc. ($1.3k) + Salidas caja ($8k)', value: '-$45,550.00', negative: true },
    { title: 'Flujo de efectivo neto en el periodo', detail: 'Diferencia neta física que ingresó a cajas activas', value: '+$18,650.00', total: true },
  ];

  readonly categories: Category[] = [
    { name: 'Insumos y materia prima', amount: '$14,800.00', percentage: '43.3%', width: 92 },
    { name: 'Servicios básicos', amount: '$8,200.00', percentage: '24.0%', width: 51 },
    { name: 'Mantenimiento y reparaciones', amount: '$5,600.00', percentage: '16.4%', width: 35 },
    { name: 'Sin categoría (Gastos libres)', amount: '$5,600.00', percentage: '16.3%', width: 34 },
  ];

  readonly viewMovements = output<void>();
  readonly registerExpense = output<void>();
  readonly registerIncome = output<void>();
  readonly analysis = output<void>();
  readonly financialCategories = output<void>();
  readonly manageCategories = output<void>();

  select(period: string): void {
    this.period.set(period);
  }
}
