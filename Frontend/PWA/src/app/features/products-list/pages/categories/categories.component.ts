import { SgfidmIconComponent } from './../../../../shared/components/atoms/icon/sgfidm-icon.component';
import { SgfidmIconButtonComponent } from '../../../../shared/components/atoms/icon-button/sgfidm-icon-button.component';
import { Component, inject, signal } from '@angular/core';
import { Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmPaginationComponent } from '../../../../shared/components/molecules/pagination/sgfidm-pagination.component';
import { SgfidmTabsComponent } from '../../../../shared/components/atoms/tabs/sgfidm-tabs.component';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';

interface Categoria {
  code: string;
  name: string;
  description: string;
  productos: number;
  archivada?: boolean;
}

/**
 * PROD-05 — Productos: Categorías (Módulo 04), mode Solo.
 * Canon Figma 1045:134800. Categorías opcionales, sin predefinidas.
 *
 * PROD-05a alta implementada. ToDo: edit categoría, archivado/reactivación
 * y menú de actions.
 */
@Component({
  standalone: true,
  imports: [SgfidmIconComponent, SgfidmIconButtonComponent,
    SgfidmPanelCardComponent,
    SgfidmPaginationComponent,
    SgfidmTabsComponent,
    SgfidmButtonComponent,
  ],
  selector: 'sgfidm-categorias',
  templateUrl: './categories.component.html',
  styleUrl: './categories.component.scss',
})
export class CategoriasComponent {
  private readonly router = inject(Router);

  readonly tabs = ['Activas', 'Archivadas'];
  readonly tab = signal('Activas');
  readonly pagina = signal(1);
  readonly info = signal('');

  readonly categorias: Categoria[] = [
    { code: 'CAT-001', name: 'Café y té', description: 'Café, infusiones y bebidas calientes', productos: 12 },
    { code: 'CAT-002', name: 'Panadería', description: 'Pan y repostería', productos: 8 },
    { code: 'CAT-003', name: 'Accesorios', description: 'Artículos complementarios', productos: 3 },
    { code: 'CAT-004', name: 'Temporada', description: 'Productos de temporada', productos: 0 },
  ];

  readonly visibles = () =>
    this.categorias.filter((c) => (this.tab() === 'Activas' ? !c.archivada : !!c.archivada));

  get total(): string {
    return String(this.categorias.filter((c) => !c.archivada).length);
  }

  volver(): void {
    this.router.navigate(['/products']);
  }

  nueva(): void {
    this.router.navigate(['/products/categories/nueva']);
  }
}


