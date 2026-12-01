import { Component, inject } from '@angular/core';
import { Router } from '@angular/router';
import { SgfidmPanelCardComponent } from '../../molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmButtonComponent } from '../../atoms/button/sgfidm-button.component';

/** Close DTO preserved for compatibility with previous uses. */
export interface CashSessionDto {
  id: string;
  branch: string;
  totalSale: string;
  status: string;
}

/**
 * SgfidmCajaOrganism — CAJ-01 Cash view in Solo mode (Figma 1145:83635).
 *
 * Implicit branch SUC-001, single active owner session and
 * close history. No branch selector or employee filter.
 */
@Component({
  selector: 'sgfidm-caja-organism',
  standalone: true,
  imports: [SgfidmPanelCardComponent, SgfidmButtonComponent],
  templateUrl: './sgfidm-caja-organism.component.html',
  styleUrl: './sgfidm-caja-organism.component.scss',
})
export class SgfidmCajaOrganismComponent {
  private readonly router = inject(Router);

  readonly closures = [
    { id: 'CAJ-001', employee: 'Ana Martínez', date: 'Ayer · 06:30 PM', expected: '$6,200.00', counted: '$6,200.00', result: 'Cuadrada', difference: '$0.00' },
    { id: 'CAJ-098', employee: 'Ana Martínez', date: '08/11 · 07:15 PM', expected: '$4,100.00', counted: '$4,150.00', result: 'Sobrante', difference: '+$50.00' },
    { id: 'CAJ-095', employee: 'Ana Martínez', date: '07/11 · 06:45 PM', expected: '$5,800.00', counted: '$5,780.00', result: 'Faltante', difference: '−$20.00' },
    { id: 'CAJ-091', employee: 'Ana Martínez', date: '06/11 · 07:00 PM', expected: '$3,950.00', counted: '$3,950.00', result: 'Cuadrada', difference: '$0.00' },
    { id: 'CAJ-087', employee: 'Ana Martínez', date: '05/11 · 06:30 PM', expected: '$5,120.00', counted: '$5,120.00', result: 'Cuadrada', difference: '$0.00' },
  ];

  navigate(route: string): void {
    this.router.navigate([route]);
  }
}
