import { Component, input, output, signal } from '@angular/core';
import { CommonModule } from '@angular/common';
import { SgfidmButtonComponent } from '../../../atoms/button/sgfidm-button.component';

/** DTO of tour step (P7). */
export interface P7StepDto {
  title: string;
  message: string;
}

/**
 * SgfidmP7TourPrimerUso — P7 First Use Tour pattern of the SGFIDM Design System.
 *
 * P7 "First Use Tour": 4 steps · "Skip tour" always visible · linked to User, not device.
 *
 * Usage:
 *   <sgfidm-p7-tour-primer-uso [steps]="steps" (finish)="onFinish()" />
 */
@Component({
  selector: 'sgfidm-p7-tour-primer-uso',
  standalone: true,
  imports: [CommonModule, SgfidmButtonComponent],
  templateUrl: './sgfidm-p7-tour-primer-uso.component.html',
  styleUrl: './sgfidm-p7-tour-primer-uso.component.scss',
})
export class SgfidmP7TourPrimerUsoComponent {
  /** Tour steps. */
  steps = input<P7StepDto[]>([]);

  /** Current step index. */
  step = signal(0);

  /** Emits when advancing to the next step. */
  nextStep = output<number>();

  /** Emits when going back one step. */
  prevStep = output<number>();

  /** Emits when skipping the tour ("Skip tour" always visible). */
  skipTour = output<void>();

  /** Emits when finishing the tour (last step). */
  finishTour = output<void>();

  /** true if it is the last step. */
  get isLastStep(): boolean {
    return this.step() >= this.steps().length - 1;
  }

  /** Current step (from the list). */
  get currentStep(): P7StepDto | undefined {
    return this.steps()[this.step()];
  }

  onNext(): void {
    if (this.isLastStep) {
      this.finishTour.emit();
    } else {
      this.nextStep.emit(this.step() + 1);
    }
  }

  onPrev(): void {
    this.prevStep.emit(this.step() - 1);
  }

  onSkip(): void {
    this.skipTour.emit();
  }
}
