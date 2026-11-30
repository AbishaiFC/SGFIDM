import { TestBed } from '@angular/core/testing';
import { SgfidmSelectComponent } from './sgfidm-select.component';

describe('SgfidmSelectComponent', () => {
  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [SgfidmSelectComponent],
    }).compileComponents();
  });

  const preparar = (opciones: string[], valor = '') => {
    const fixture = TestBed.createComponent(SgfidmSelectComponent);
    fixture.componentRef.setInput('options', opciones);
    fixture.componentRef.setInput('value', valor);
    fixture.detectChanges();
    return fixture;
  };

  it('debe crear el componente', () => {
    expect(preparar(['A', 'B']).componentInstance).toBeTruthy();
  });

  it('debe renderizar el disparador con el valor actual', () => {
    const fixture = preparar(['A', 'B'], 'B');
    const disparador = (fixture.nativeElement as HTMLElement).querySelector('[role="combobox"]');

    expect(disparador?.getAttribute('aria-expanded')).toBe('false');
    expect(disparador?.textContent).toContain('B');
  });

  it('debe abrir la lista con role listbox y opciones', () => {
    const fixture = preparar(['A', 'B']);
    const disparador = (fixture.nativeElement as HTMLElement).querySelector<HTMLButtonElement>('[role="combobox"]');

    disparador?.click();
    fixture.detectChanges();

    expect((fixture.nativeElement as HTMLElement).querySelector('[role="listbox"]')).toBeTruthy();
    expect((fixture.nativeElement as HTMLElement).querySelectorAll('[role="option"]').length).toBe(2);
  });

  it('debe actualizar el valor y emitir al elegir una opción', () => {
    const fixture = preparar(['A', 'B']);
    let emitido = '';
    fixture.componentInstance.selectionChange.subscribe((opcion) => (emitido = opcion));

    (fixture.nativeElement as HTMLElement).querySelector<HTMLButtonElement>('[role="combobox"]')?.click();
    fixture.detectChanges();
    (fixture.nativeElement as HTMLElement).querySelectorAll<HTMLButtonElement>('[role="option"]')[1].click();
    fixture.detectChanges();

    expect(fixture.componentInstance.value()).toBe('B');
    expect(emitido).toBe('B');
    expect(fixture.componentInstance.abierto()).toBe(false);
  });

  it('debe cerrar con Escape', () => {
    const fixture = preparar(['A', 'B']);
    const disparador = (fixture.nativeElement as HTMLElement).querySelector<HTMLButtonElement>('[role="combobox"]');

    disparador?.click();
    fixture.detectChanges();
    disparador?.dispatchEvent(new KeyboardEvent('keydown', { key: 'Escape', bubbles: true }));
    fixture.detectChanges();

    expect(fixture.componentInstance.abierto()).toBe(false);
  });

  it('no debe abrirse cuando está deshabilitado', () => {
    const fixture = preparar(['A', 'B']);
    fixture.componentRef.setInput('disabled', true);
    fixture.detectChanges();

    (fixture.nativeElement as HTMLElement).querySelector<HTMLButtonElement>('[role="combobox"]')?.click();
    fixture.detectChanges();

    expect(fixture.componentInstance.abierto()).toBe(false);
  });
});
