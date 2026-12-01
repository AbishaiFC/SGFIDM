import { SgfidmIconComponent } from './../../../../shared/components/atoms/icon/sgfidm-icon.component';
import { Component, inject, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmFormFieldComponent } from '../../../../shared/components/molecules/form-field/sgfidm-form-field.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';
import { SgfidmDividerComponent } from '../../../../shared/components/atoms/divider/sgfidm-divider.component';
import { SgfidmSelectComponent } from '../../../../shared/components/molecules/select/sgfidm-select.component';
import { Product } from '../../../../models/producto.model';

/**
 * PROD-02 — Productos: Registrar (Módulo 04), en modo Solo (Figma 1145:84769).
 *
 * Reutiliza el PanelCard (molécula), FormField (molécula que envuelve el input)
 * y Button. Para el selector y el textarea no existe una molécula en el DS:
 * se estilizan con los tokens SGFIDM sin usar el átomo text-field directamente.
 */
@Component({
  standalone: true,
  imports: [SgfidmIconComponent, FormsModule, SgfidmPanelCardComponent, SgfidmFormFieldComponent, SgfidmButtonComponent, SgfidmDividerComponent, SgfidmSelectComponent],
  selector: 'sgfidm-registrar-producto',
  styleUrl: './registrar-producto.component.scss',
  templateUrl: './registrar-producto.component.html',
})
export class RegistrarProductoComponent {
  private readonly router = inject(Router);

  readonly code = signal('PROD-129');
  readonly name = signal('');
  readonly barcode = signal('');
  readonly category = signal('Sin categoría');
  readonly price = signal('');
  readonly cost = signal('');
  readonly description = signal('');
  readonly unitOfMeasure = signal('Unidad');
  readonly minStock = signal('0');

  readonly unidades = ['Unidad', 'Caja', 'Paquete', 'Kilogramo', 'Litro', 'Metro'];
  readonly categorias = ['Sin categoría'];
  readonly maxName = 120;
  readonly maxBarcode = 50;
  readonly maxDescription = 500;

  readonly error = signal('');

  get descriptionLength(): number {
    return this.description().length;
  }

  onRegister(): void {
    const name = this.name().trim();
    if (!name) {
      this.error.set('El nombre del producto es obligatorio.');
      return;
    }
    if (name.length > this.maxName) {
      this.error.set(`El nombre no puede superar los ${this.maxName} caracteres.`);
      return;
    }

    const priceTexto = this.price().trim();
    const price = Number(priceTexto.replace(/,/g, ''));
    if (!priceTexto || !Number.isFinite(price) || price < 0) {
      this.error.set('Ingresa un precio de venta válido.');
      return;
    }

    const costTexto = this.cost().trim();
    const cost = costTexto ? Number(costTexto.replace(/,/g, '')) : undefined;
    if (cost !== undefined && (!Number.isFinite(cost) || cost < 0)) {
      this.error.set('Ingresa un costo de adquisición válido.');
      return;
    }

    const stock = Number(this.minStock());
    if (!Number.isFinite(stock) || stock < 0) {
      this.error.set('Ingresa un stock mínimo válido.');
      return;
    }

    const producto: Product = {
      code: this.code().trim() || 'PROD-129',
      name: this.name(),
      barcode: this.barcode().trim() || undefined,
      category: this.category() === 'Sin categoría' ? undefined : this.category(),
      salePrice: price,
      acquisitionCost: cost,
      description: this.description().trim() || undefined,
      minStock: stock,
      currentStock: 0,
      unitOfMeasure: this.unitOfMeasure(),
      active: true,
      createdAt: new Date(),
    };

    try {
      const existentes: Product[] = JSON.parse(localStorage.getItem('sgfidm-productos') || '[]');
      localStorage.setItem('sgfidm-productos', JSON.stringify([...existentes, producto]));
      // INICIO-02: el primer producto completa el ítem del checklist.
      localStorage.setItem('sgfidm-primer-producto', 'true');
    } catch {
      // Sin almacenamiento: el formulario conserva los valores en memoria.
    }
    this.router.navigate(['/dashboard']);
  }

  manageCategories(): void {
    this.router.navigate(['/productos/categorias']);
  }

  onCancel(): void {
    this.router.navigate(['/dashboard']);
  }
}
