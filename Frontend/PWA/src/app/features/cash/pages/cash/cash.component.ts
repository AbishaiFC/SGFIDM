import { Component, inject } from '@angular/core';
import { Router } from '@angular/router';
import { SgfidmButtonComponent } from '../../../../shared/components/atoms/button/sgfidm-button.component';
import { SgfidmPanelCardComponent } from '../../../../shared/components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmIconComponent } from '../../../../shared/components/atoms/icon/sgfidm-icon.component';

@Component({
  standalone: true,
  imports: [SgfidmButtonComponent, SgfidmPanelCardComponent, SgfidmIconComponent],
  selector: 'sgfidm-cash',
  styleUrl: './cash.component.scss',
  templateUrl: './cash.component.html',
})
export class cashComponent {

  private readonly router = inject(Router);

  // ToDo: Traducir a Inglés el nombre de la variable, y las claves del objeto
  readonly cierres = [
    { id: 'CAJ-001', employee: 'Ana Martínez', date: 'Ayer · 06:30 PM', esperado: '$6,200.00', contado: '$6,200.00', result: 'Cuadrada', diferencia: '$0.00' },
    { id: 'CAJ-098', employee: 'Ana Martínez', date: '08/11 · 07:15 PM', esperado: '$4,100.00', contado: '$4,150.00', result: 'Sobrante', diferencia: '+$50.00' },
    { id: 'CAJ-095', employee: 'Ana Martínez', date: '07/11 · 06:45 PM', esperado: '$5,800.00', contado: '$5,780.00', result: 'Faltante', diferencia: '−$20.00' },
    { id: 'CAJ-091', employee: 'Ana Martínez', date: '06/11 · 07:00 PM', esperado: '$3,950.00', contado: '$3,950.00', result: 'Cuadrada', diferencia: '$0.00' },
    { id: 'CAJ-087', employee: 'Ana Martínez', date: '05/11 · 06:30 PM', esperado: '$5,120.00', contado: '$5,120.00', result: 'Cuadrada', diferencia: '$0.00' },
  ];

  ir(route: string): void {
    this.router.navigate([route]);
  }
}


