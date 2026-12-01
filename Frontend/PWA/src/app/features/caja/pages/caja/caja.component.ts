import { Component } from '@angular/core';
import { SgfidmCajaOrganismComponent } from '../../../../shared/components/organisms/caja/sgfidm-caja-organism.component';

/** CajaPage — composes CAJ-01 organism in Solo mode. */
@Component({
  standalone: true,
  imports: [SgfidmCajaOrganismComponent],
  selector: 'sgfidm-caja',
  styleUrl: './caja.component.scss',
  templateUrl: './caja.component.html',
})
export class CajaComponent {}
