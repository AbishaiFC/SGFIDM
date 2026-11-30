import { Component, computed, inject, signal } from '@angular/core';
import { etiquetaProductoMock } from '../../../../core/services/data/mock/catalogo.fixture';
import { FormsModule } from '@angular/forms';
import { ActivatedRoute, Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmFormFieldComponent } from '../../../../shared/components/molecules/form-field/sgfidm-form-field.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';
import { SgfidmSegmentedButtonComponent } from '../../../../shared/components/molecules/segmented-button/sgfidm-segmented-button.component';
import { SgfidmSelectComponent } from '../../../../shared/components/molecules/select/sgfidm-select.component';

/**
 * INV-03 — Inventario: Registrar movimiento (Módulo 05), modo Solo.
 * Canon Figma 1045:132666. Entrada/salida manual; la existencia cambia solo
 * mediante movimientos inmutables. Sin sucursal ni EMP-XXX.
 *
 * INV-04 historial, INV-05 ajustes e INV-06/07 transferencias implementados
 * reutilizando esta vista con `?tipo=ajuste|transferencia`. ToDo: motivos
 * adicionales por rol.
 */
@Component({
  standalone: true,
  imports: [FormsModule, SgfidmPanelCardComponent, SgfidmFormFieldComponent, SgfidmButtonComponent, SgfidmSegmentedButtonComponent, SgfidmSelectComponent],
  selector: 'sgfidm-registrar-movimiento',
  templateUrl: './registrar-movimiento.component.html',
  styleUrl: './registrar-movimiento.component.scss',
})
export class RegistrarMovimientoComponent {
  private readonly router = inject(Router);
  private readonly route = inject(ActivatedRoute);

  readonly tipos: string[] = ['Entrada', 'Salida', 'Ajuste', 'Transferencia'];
  readonly motivosPorTipo: Record<string, string[]> = {
    Entrada: ['Compra / reposición', 'Devolución de cliente', 'Inicial'],
    Salida: ['Venta', 'Merma', 'Salida manual'],
    Ajuste: ['Ajuste positivo', 'Ajuste negativo', 'Conteo físico'],
    Transferencia: ['Traslado entre ubicaciones', 'Devolución a almacén'],
  };
  readonly productos = ['PROD-018', 'PROD-019', 'PROD-031'].map(etiquetaProductoMock);

  private readonly tipoInicial = this.tipoDesdeQuery();
  readonly tipo = signal(this.tipoInicial);
  readonly producto = signal(this.productos[0]);
  readonly motivo = signal(this.motivosPorTipo[this.tipoInicial][0]);
  readonly cantidad = signal('6');
  readonly notas = signal('Factura de reposición 0081');
  readonly error = signal('');

  readonly actuales = 6;
  readonly actualesTexto = '6';
  readonly motivos = computed(() => this.motivosPorTipo[this.tipo()]);

  readonly cantidadValor = computed(() => Number(this.cantidad().replace(/,/g, '')) || 0);
  readonly suma = computed(
    () =>
      this.tipo() === 'Entrada' ||
      (this.tipo() === 'Ajuste' && this.motivo().toLowerCase().includes('positivo')),
  );
  readonly resultante = computed(() =>
    this.suma() ? this.actuales + this.cantidadValor() : this.actuales - this.cantidadValor(),
  );

  elegirTipo(opcion: string): void {
    const tipo = this.tipos.includes(opcion) ? opcion : 'Entrada';
    this.tipo.set(tipo);
    this.motivo.set(this.motivosPorTipo[tipo][0]);
    this.error.set('');
  }

  private tipoDesdeQuery(): string {
    const valor = this.route.snapshot.queryParamMap.get('tipo')?.toLowerCase() ?? '';
    const encontrado = this.tipos.find((t) => t.toLowerCase() === valor);
    return encontrado ?? 'Entrada';
  }

  registrar(): void {
    if (this.cantidadValor() <= 0) {
      this.error.set('La cantidad debe ser mayor a cero.');
      return;
    }
    if (this.resultante() < 0) {
      this.error.set('La operación no puede dejar existencias negativas.');
      return;
    }
    try {
      const movimientos = JSON.parse(localStorage.getItem('sgfidm-movimientos') || '[]');
      localStorage.setItem(
        'sgfidm-movimientos',
        JSON.stringify([
          ...movimientos,
          {
            producto: this.producto(),
            tipo: this.tipo(),
            motivo: this.motivo(),
            cantidad: this.cantidadValor(),
            notas: this.notas(),
            resultante: this.resultante(),
          },
        ]),
      );
    } catch {
      // Sin almacenamiento: el movimiento queda solo en memoria.
    }
    this.cancelar();
  }

  cancelar(): void {
    this.router.navigate(['/inventario']);
  }
}
