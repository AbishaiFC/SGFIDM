import { TestBed } from '@angular/core/testing';
import { SgfidmSegmentedButtonComponent } from './sgfidm-segmented-button.component';

describe('SgfidmSegmentedButtonComponent', () => {
  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [SgfidmSegmentedButtonComponent],
    }).compileComponents();
  });

  it('debe crear el componente', () => {
    const fixture = TestBed.createComponent(SgfidmSegmentedButtonComponent);
    expect(fixture.componentInstance).toBeTruthy();
  });

  it('debe renderizar las opciones como radiogroup', () => {
    const fixture = TestBed.createComponent(SgfidmSegmentedButtonComponent);
    fixture.componentRef.setInput('options', ['Entrada', 'Salida']);
    fixture.componentRef.setInput('value', 'Entrada');
    fixture.detectChanges();

    const compiled = fixture.nativeElement as HTMLElement;
    const segmentos = compiled.querySelectorAll('[role="radio"]');

    expect(compiled.querySelector('[role="radiogroup"]')).toBeTruthy();
    expect(segmentos.length).toBe(2);
    expect(segmentos[0]?.getAttribute('aria-checked')).toBe('true');
    expect(segmentos[1]?.getAttribute('aria-checked')).toBe('false');
  });

  it('debe marcar solo el segmento activo con el check', () => {
    const fixture = TestBed.createComponent(SgfidmSegmentedButtonComponent);
    fixture.componentRef.setInput('options', ['Entrada', 'Salida']);
    fixture.componentRef.setInput('value', 'Salida');
    fixture.detectChanges();

    const compiled = fixture.nativeElement as HTMLElement;
    const check = compiled.querySelector('.sgfidm-segmented__check');

    expect(check).toBeTruthy();
    expect(check?.closest('[role="radio"]')?.textContent).toContain('Salida');
    expect(compiled.querySelectorAll('.sgfidm-segmented__check').length).toBe(1);
  });

  it('debe actualizar el valor y emitir al seleccionar', () => {
    const fixture = TestBed.createComponent(SgfidmSegmentedButtonComponent);
    fixture.componentRef.setInput('options', ['Entrada', 'Salida']);
    fixture.componentRef.setInput('value', 'Entrada');
    fixture.detectChanges();

    let emitido = '';
    fixture.componentInstance.selectionChange.subscribe((opcion) => (emitido = opcion));

    const segmentos = (fixture.nativeElement as HTMLElement).querySelectorAll<HTMLButtonElement>('[role="radio"]');
    segmentos[1].click();
    fixture.detectChanges();

    expect(fixture.componentInstance.value()).toBe('Salida');
    expect(emitido).toBe('Salida');
  });

  it('debe mover la selección con ArrowRight', () => {
    const fixture = TestBed.createComponent(SgfidmSegmentedButtonComponent);
    fixture.componentRef.setInput('options', ['Entrada', 'Salida']);
    fixture.componentRef.setInput('value', 'Entrada');
    fixture.detectChanges();

    const segmentos = (fixture.nativeElement as HTMLElement).querySelectorAll<HTMLButtonElement>('[role="radio"]');
    const evento = new KeyboardEvent('keydown', { key: 'ArrowRight', bubbles: true, cancelable: true });
    segmentos[0].dispatchEvent(evento);
    fixture.detectChanges();

    expect(fixture.componentInstance.value()).toBe('Salida');
    expect(evento.defaultPrevented).toBe(true);
  });

  it('no debe reaccionar cuando está deshabilitado', () => {
    const fixture = TestBed.createComponent(SgfidmSegmentedButtonComponent);
    fixture.componentRef.setInput('options', ['Entrada', 'Salida']);
    fixture.componentRef.setInput('value', 'Entrada');
    fixture.componentRef.setInput('disabled', true);
    fixture.detectChanges();

    let emitido = '';
    fixture.componentInstance.selectionChange.subscribe((opcion) => (emitido = opcion));

    const segmentos = (fixture.nativeElement as HTMLElement).querySelectorAll<HTMLButtonElement>('[role="radio"]');
    segmentos[1].click();

    expect(fixture.componentInstance.value()).toBe('Entrada');
    expect(emitido).toBe('');
  });
});
