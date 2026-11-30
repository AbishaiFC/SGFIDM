import { TestBed } from '@angular/core/testing';
import { SgfidmIconButtonComponent } from './sgfidm-icon-button.component';

describe('SgfidmIconButtonComponent', () => {
  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [SgfidmIconButtonComponent],
    }).compileComponents();
  });

  it('debe crear el componente', () => {
    const fixture = TestBed.createComponent(SgfidmIconButtonComponent);
    expect(fixture.componentInstance).toBeTruthy();
  });

  it('debe tener valores por defecto correctos', () => {
    const fixture = TestBed.createComponent(SgfidmIconButtonComponent);
    const component = fixture.componentInstance;
    expect(component.type()).toBe('standard');
    expect(component.disabled()).toBe(false);
  });

  it('debe soportar ambos tipos: standard y filled', () => {
    const fixture = TestBed.createComponent(SgfidmIconButtonComponent);
    const component = fixture.componentInstance;

    fixture.componentRef.setInput('type', 'standard');
    expect(component.type()).toBe('standard');

    fixture.componentRef.setInput('type', 'filled');
    expect(component.type()).toBe('filled');
  });

  it('debe aplicar la clase de foco compartida y las clases de tipo', () => {
    const fixture = TestBed.createComponent(SgfidmIconButtonComponent);
    fixture.componentRef.setInput('type', 'filled');
    fixture.detectChanges();

    const button = (fixture.nativeElement as HTMLElement).querySelector('button');

    expect(button?.classList.contains('sgfidm-focus-ring')).toBe(true);
    expect(button?.classList.contains('sgfidm-icon-button--filled')).toBe(true);
    expect(button?.style.width).toBe('');
  });

  it('debe enlazar aria-label y title al botón interior', () => {
    const fixture = TestBed.createComponent(SgfidmIconButtonComponent);
    fixture.componentRef.setInput('ariaLabel', 'Cerrar sesión');
    fixture.detectChanges();

    const button = (fixture.nativeElement as HTMLElement).querySelector('button');

    expect(button?.getAttribute('aria-label')).toBe('Cerrar sesión');
    expect(button?.getAttribute('title')).toBe('Cerrar sesión');
  });

  it('no debe emitir click si está deshabilitado', () => {
    const fixture = TestBed.createComponent(SgfidmIconButtonComponent);
    const component = fixture.componentInstance;

    let clicked = false;
    component.click.subscribe(() => (clicked = true));

    fixture.componentRef.setInput('disabled', true);
    component.onClick(new Event('click'));

    expect(clicked).toBe(false);
  });

  it('debe emitir click cuando no está deshabilitado', () => {
    const fixture = TestBed.createComponent(SgfidmIconButtonComponent);
    const component = fixture.componentInstance;

    let clicked = false;
    component.click.subscribe(() => (clicked = true));

    fixture.componentRef.setInput('disabled', false);
    component.onClick(new Event('click'));

    expect(clicked).toBe(true);
  });

  it('debe prevenir el evento por defecto cuando está deshabilitado', () => {
    const fixture = TestBed.createComponent(SgfidmIconButtonComponent);
    const component = fixture.componentInstance;

    const event = new Event('click', { cancelable: true });
    const preventDefaultSpy = vi.spyOn(event, 'preventDefault');

    fixture.componentRef.setInput('disabled', true);
    component.onClick(event);

    expect(preventDefaultSpy).toHaveBeenCalled();
  });
});
