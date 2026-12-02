import { Component } from '@angular/core';
import { SgfidmCajaOrganismComponent } from '../../../../shared/components/organisms/cash/sgfidm-cash-organism.component';

/** CajaPage — compone el organismo CAJ-01 en modo Solo. */
@Component({
  standalone: true,
  imports: [SgfidmCajaOrganismComponent],
  selector: 'sgfidm-caja',
  styleUrl: './cash.component.scss',
  templateUrl: './cash.component.html',
})
export class CajaComponent {}


