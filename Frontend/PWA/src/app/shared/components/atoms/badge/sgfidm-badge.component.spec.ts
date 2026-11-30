import { TestBed } from '@angular/core/testing';
import { SgfidmBadgeComponent } from './sgfidm-badge.component';

describe('SgfidmBadgeComponent', () => {
  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [SgfidmBadgeComponent],
    }).compileComponents();
  });

  it('debe crear el componente', () => {
    const fixture = TestBed.createComponent(SgfidmBadgeComponent);
    expect(fixture.componentInstance).toBeTruthy();
  });

  it('debe tener variante neutral por defecto', () => {
    const fixture = TestBed.createComponent(SgfidmBadgeComponent);
    const component = fixture.componentInstance;
    expect(component.variant()).toBe('neutral');
    fixture.detectChanges();

    const badge = fixture.nativeElement.querySelector('.sgfidm-badge') as HTMLElement;
    expect(badge.classList.contains('sgfidm-badge--error')).toBe(false);
    expect(badge.classList.contains('sgfidm-badge--warning')).toBe(false);
    expect(badge.classList.contains('sgfidm-badge--info')).toBe(false);
    expect(badge.classList.contains('sgfidm-badge--success')).toBe(false);
  });

  it('debe aplicar una clase de variante por cada estado', () => {
    const fixture = TestBed.createComponent(SgfidmBadgeComponent);
    const badge = fixture.nativeElement.querySelector('.sgfidm-badge') as HTMLElement;
    const variants: Array<'error' | 'warning' | 'info' | 'success'> = [
      'error',
      'warning',
      'info',
      'success',
    ];

    variants.forEach((variant) => {
      fixture.componentRef.setInput('variant', variant);
      fixture.detectChanges();

      expect(badge.classList.contains(`sgfidm-badge--${variant}`)).toBe(true);
      expect(
        variants.some(
          (other) => other !== variant && badge.classList.contains(`sgfidm-badge--${other}`),
        ),
      ).toBe(false);
    });
  });

  it('debe soportar todas las variantes definidas en el Design System', () => {
    const fixture = TestBed.createComponent(SgfidmBadgeComponent);
    const component = fixture.componentInstance;

    const variants: Array<'neutral' | 'error' | 'warning' | 'info' | 'success'> = [
      'neutral',
      'error',
      'warning',
      'info',
      'success',
    ];

    variants.forEach((v) => {
      fixture.componentRef.setInput('variant', v);
      expect(component.variant()).toBe(v);
    });
  });

  it('debe renderizar el badge con la variante indicada', () => {
    const fixture = TestBed.createComponent(SgfidmBadgeComponent);
    fixture.componentRef.setInput('variant', 'error');
    fixture.detectChanges();

    const compiled = fixture.nativeElement as HTMLElement;
    const badge = compiled.querySelector('.sgfidm-badge') as HTMLElement;

    expect(badge).toBeTruthy();
    expect(badge.classList.contains('sgfidm-badge')).toBe(true);
    expect(badge.classList.contains('sgfidm-badge--error')).toBe(true);
  });
});
