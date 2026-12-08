import { SgfidmIconComponent } from './../../atoms/icon/sgfidm-icon.component';
import { Component, output, signal } from '@angular/core';
import { SgfidmPanelCardComponent } from '../../molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmIndicatorCardComponent } from '../../molecules/indicator-card/sgfidm-indicator-card.component';
import { SgfidmButtonComponent } from '../../atoms/button/sgfidm-button.component';
import { SgfidmSegmentedButtonComponent } from '../../molecules/segmented-button/sgfidm-segmented-button.component';

interface Fila {
  title: string;
  detail: string;
  valor: string;
  negativo?: boolean;
  total?: boolean;
}

interface Categoria {
  name: string;
  monto: string;
  porcentaje: string;
  ancho: number;
}

/**
 * SgfidmFinanzasOrganism — Resumen financiero (FIN-01, Módulo 08) en mode Solo.
 * Canon adaptado del prototype Figma 1045:120710 (Con Empleados): sin branch
 * ni filters por EMP-XXX. Compone PanelCard, IndicatorCard y Button del DS.
 *
 * FIN-02..07 y FIN-09/10 están implementados como vistas del módulo.
 * ToDo: vinculación retroactiva de gastos no vinculados a cash.
 */
@Component({
  selector: 'sgfidm-finanzas-organism',
  standalone: true,
  imports: [SgfidmIconComponent, SgfidmPanelCardComponent, SgfidmIndicatorCardComponent, SgfidmButtonComponent, SgfidmSegmentedButtonComponent],
  templateUrl: './sgfidm-finance-organism.component.html',
  styleUrl: './sgfidm-finance-organism.component.scss',
})
export class SgfidmFinanzasOrganismComponent {
  readonly periodos = ['Hoy', 'Semana', 'Este mes', 'Mes anterior'];
  readonly periodo = signal('Este mes');

  readonly indicadores = [
    { eyebrow: 'INGRESOS TOTALES (VENTAS + EXTRAORD.)', value: '$128,450.00', delta: '↑ +12.4% vs mes anterior' },
    { eyebrow: 'GASTOS TOTALES DEL business', value: '$34,200.00', delta: '↓ -3.1% vs mes anterior' },
    { eyebrow: 'UTILIDAD NETA COMERCIAL', value: '$42,150.00', delta: 'Estimada · ↑ +8.5% (Margen: 32.8%)' },
    { eyebrow: 'FLUJO DE EFECTIVO NETO (cash)', value: '+$18,650.00', delta: 'Dinero físico neto en cash' },
  ];

  readonly comercial: Fila[] = [
    { title: 'Ingresos por ventas (POS)', detail: 'Neto de cancelaciones y devoluciones', valor: '$118,450.00' },
    { title: 'Ingresos manuales extraordinarios (ING)', detail: 'Venta de activos, préstamos recibidos', valor: '+$10,000.00' },
    { title: 'Costo de mercancía vendida (CMV)', detail: 'Costo congelado de productos vendidos', valor: '-$52,100.00', negativo: true },
    { title: 'Utilidad broute comercial', detail: 'Margen bruto: 59.4% (Ingresos − CMV)', valor: '$76,350.00', total: true },
    { title: 'Gastos operativos del periodo (GAS)', detail: 'Salidas operativas del business', valor: '-$34,200.00', negativo: true },
  ];

  readonly efectivo: Fila[] = [
    { title: 'Entradas totales de efectivo en cash', detail: 'Ventas efvo ($58.2k) + Ingresos efvo ($4k) + Manuales cash ($2k)', valor: '+$64,200.00' },
    { title: 'Salidas totales de efectivo en cash', detail: 'Gastos efvo ($38.3k) + Devoluc. ($1.3k) + Salidas cash ($8k)', valor: '-$45,550.00', negativo: true },
    { title: 'Flujo de efectivo neto en el periodo', detail: 'Diferencia neta física que ingresó a cashs activas', valor: '+$18,650.00', total: true },
  ];

  readonly categorias: Categoria[] = [
    { name: 'Insumos y materia prima', monto: '$14,800.00', porcentaje: '43.3%', ancho: 92 },
    { name: 'Servicios básicos', monto: '$8,200.00', porcentaje: '24.0%', ancho: 51 },
    { name: 'Mantenimiento y reparaciones', monto: '$5,600.00', porcentaje: '16.4%', ancho: 35 },
    { name: 'Sin categoría (Gastos libres)', monto: '$5,600.00', porcentaje: '16.3%', ancho: 34 },
  ];

  readonly verMovimientos = output<void>();
  readonly registrarGasto = output<void>();
  readonly registrarIngreso = output<void>();
  readonly analisis = output<void>();
  readonly categoriasFinancieras = output<void>();
  readonly gestionarCategorias = output<void>();

  seleccionar(periodo: string): void {
    this.periodo.set(periodo);
  }
}

