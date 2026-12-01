import { Component, input } from '@angular/core';
import { CommonModule } from '@angular/common';

/**
 * SgfidmAuthCard — Molecule container for authentication forms.
 *
 * Elevated centered surface with business logo (placeholder), screen title,
 * optional subtitle and content slot via ng-content.
 * Covers AUTH-01, AUTH-02 to AUTH-12 and the employee screens suite.
 *
 * Usage:
 *   <sgfidm-auth-card title="Iniciar sesión" subtitle="Accede a tu cuenta">
 *     <sgfidm-form-field ... />
 *     <sgfidm-button ... />
 *   </sgfidm-auth-card>
 */
@Component({
  selector: 'sgfidm-auth-card',
  standalone: true,
  imports: [CommonModule],
  templateUrl: './sgfidm-auth-card.component.html',
  styleUrl: './sgfidm-auth-card.component.scss',
})
export class SgfidmAuthCardComponent {
  title     = input.required<string>();
  subtitle  = input<string>('');
  showLogo  = input<boolean>(true);
  logoText  = input<string>('SGFIDM');
  /** Wide variant (560px) used by AUTH screens in Figma. */
  wide      = input<boolean>(false);
}
