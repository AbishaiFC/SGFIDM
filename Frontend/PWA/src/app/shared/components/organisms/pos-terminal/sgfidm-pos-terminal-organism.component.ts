import { productoMock } from '../../../../core/services/data/mock/catalogo.fixture';
import { SgfidmIconComponent } from './../../atoms/icon/sgfidm-icon.component';
import { SgfidmIconButtonComponent } from '../../atoms/icon-button/sgfidm-icon-button.component';
import { Component, computed, HostListener, inject, input, output, signal } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmSearchBarComponent } from '../../molecules/search-bar/sgfidm-search-bar.component';
import { SgfidmButtonComponent } from '../../atoms/button/sgfidm-button.component';

/** DTO of totals line of POS organism (compatibility with previous uses). */
export interface PosTotalsLineDto {
  label: string;
  value: string;
  total?: boolean;
  hasDivider?: boolean;
}

interface Producto {
  nombre: string;
  codigo: string;
  precio: number;
  stock: number;
}

interface LineaCarrito {
  producto: Producto;
  cantidad: number;
}

/**
 * SgfidmPosTerminalOrganism — POS-01 terminal in Solo mode (Figma 1145:82203).
 *
 * Implicit branch (SUC-001), no employee filter. Cart, global discount and
 * totals are calculated locally with mock data.
 */
@Component({
  selector: 'sgfidm-pos-terminal-organism',
  standalone: true,
  imports: [SgfidmIconComponent, SgfidmIconButtonComponent,
    CommonModule,
    FormsModule,
    SgfidmPanelCardComponent,
    SgfidmSearchBarComponent,
    SgfidmButtonComponent,
  ],
  templateUrl: './sgfidm-pos-terminal-organism.component.html',
  styleUrl: './sgfidm-pos-terminal-organism.component.scss',
})
export class SgfidmPosTerminalOrganismComponent {
  private readonly router = inject(Router);

  // Inputs preserved for compatibility; Solo view uses local state.
  cartLines = input<{ label: string; empty?: boolean }[]>([]);
  totals = input<PosTotalsLineDto[]>([]);
  pagarDisabled = input(false);

  /** Opens POS-02 modal with current cart total. */
  readonly pagar = output<number>();

  readonly sugerencias: Producto[] = [
    { nombre: productoMock('PROD-018').nombre, codigo: `${productoMock('PROD-018').codigo} · ${productoMock('PROD-018').codigoBarras}`, precio: 180, stock: productoMock('PROD-018').existencias },
    { nombre: productoMock('PROD-022').nombre, codigo: `${productoMock('PROD-022').codigo} · ${productoMock('PROD-022').codigoBarras}`, precio: 320, stock: productoMock('PROD-022').existencias },
    { nombre: productoMock('PROD-031').nombre, codigo: `${productoMock('PROD-031').codigo} · ${productoMock('PROD-031').codigoBarras}`, precio: 45, stock: productoMock('PROD-031').existencias },
    { nombre: 'Grano descafeinado', codigo: 'PROD-047 · 7501031310057', precio: 210, stock: 0 },
  ];

  readonly carrito = signal<LineaCarrito[]>([
    { producto: this.sugerencias[0], cantidad: 2 },
    { producto: this.sugerencias[1], cantidad: 1 },
    { producto: this.sugerencias[2], cantidad: 4 },
  ]);

  readonly descuento = signal(10);
  query = '';

  readonly productos = computed(() =>
    this.carrito().reduce((sum, linea) => sum + linea.cantidad, 0),
  );
  readonly subtotal = computed(() =>
    this.carrito().reduce((sum, linea) => sum + linea.producto.precio * linea.cantidad, 0),
  );
  readonly descuentoMonto = computed(() => (this.subtotal() * this.descuento()) / 100);
  readonly total = computed(() => this.subtotal() - this.descuentoMonto());

  get tieneDescuento(): boolean {
    return this.descuento() > 0;
  }

  monto(valor: number): string {
    return `$${valor.toFixed(2)}`;
  }

  subtotalLinea(linea: LineaCarrito): string {
    return this.monto(linea.producto.precio * linea.cantidad);
  }

  agregar(producto: Producto): void {
    if (producto.stock === 0) {
      return;
    }
    const actual = this.carrito().find((linea) => linea.producto === producto);
    if (actual) {
      this.carrito.set(
        this.carrito().map((linea) =>
          linea.producto === producto ? { ...linea, cantidad: linea.cantidad + 1 } : linea,
        ),
      );
      return;
    }
    this.carrito.set([...this.carrito(), { producto, cantidad: 1 }]);
  }

  cambiarCantidad(producto: Producto, delta: number): void {
    this.carrito.set(
      this.carrito()
        .map((linea) =>
          linea.producto === producto
            ? { ...linea, cantidad: Math.max(0, linea.cantidad + delta) }
            : linea,
        )
        .filter((linea) => linea.cantidad > 0),
    );
  }

  quitar(producto: Producto): void {
    this.carrito.set(this.carrito().filter((linea) => linea.producto !== producto));
  }

  vaciar(): void {
    this.carrito.set([]);
  }

  aplicarDescuento(): void {
    this.descuento.set(10);
  }

  quitarDescuento(): void {
    this.descuento.set(0);
  }

  onPagar(): void {
    if (this.carrito().length === 0) {
      return;
    }
    this.pagar.emit(this.total());
  }

  ir(ruta: string): void {
    this.router.navigate([ruta]);
  }

  /** F2 search · F4 scan · F9 pay · Esc close suggestions. */
  @HostListener('document:keydown', ['$event'])
  onAtajo(event: KeyboardEvent): void {
    switch (event.key) {
      case 'F2':
        event.preventDefault();
        this.enfocar('#pos-buscar input');
        break;
      case 'F4':
        event.preventDefault();
        this.enfocar('#pos-escanear button, #pos-escanear');
        break;
      case 'F9':
        event.preventDefault();
        this.onPagar();
        break;
      case 'Escape':
        this.query = '';
        (document.activeElement as HTMLElement | null)?.blur();
        break;
    }
  }

  private enfocar(selector: string): void {
    document.querySelector<HTMLElement>(selector)?.focus();
  }
}
