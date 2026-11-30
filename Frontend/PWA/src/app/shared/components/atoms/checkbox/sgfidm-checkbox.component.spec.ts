import { TestBed } from '@angular/core/testing';
import { SgfidmCheckboxComponent } from './sgfidm-checkbox.component';

describe('SgfidmCheckboxComponent', () => {
  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [SgfidmCheckboxComponent],
    }).compileComponents();
  });

  it('debe crear el componente', () => {
    const fixture = TestBed.createComponent(SgfidmCheckboxComponent);
    expect(fixture.componentInstance).toBeTruthy();
  });

  it('debe tener valores por defecto correctos', () => {
    const fixture = TestBed.createComponent(SgfidmCheckboxComponent);
    const component = fixture.componentInstance;
    expect(component.label()).toBe('');
    expect(component.checked()).toBe(false);
    expect(component.disabled()).toBe(false);
  });

  it('debe reflejar el estado checked y disabled', () => {
    const fixture = TestBed.createComponent(SgfidmCheckboxComponent);
    const component = fixture.componentInstance;

    fixture.componentRef.setInput('checked', true);
    expect(component.checked()).toBe(true);

    fixture.componentRef.setInput('disabled', true);
    expect(component.disabled()).toBe(true);
  });

  it('no debe emitir cambio si está deshabilitado', () => {
    const fixture = TestBed.createComponent(SgfidmCheckboxComponent);
    const component = fixture.componentInstance;

    let emitted = false;
    component.change.subscribe(() => (emitted = true));

    fixture.componentRef.setInput('disabled', true);
    component.onChange(new Event('change', { cancelable: true }));

    expect(emitted).toBe(false);
  });

  it('debe emitir cambio al cambiar el valor', () => {
    const fixture = TestBed.createComponent(SgfidmCheckboxComponent);
    const component = fixture.componentInstance;

    let emitted = false;
    component.change.subscribe((v) => {
      emitted = true;
    });

    const inputElement = fixture.nativeElement.querySelector('input');
    inputElement.checked = true;
    inputElement.dispatchEvent(new Event('change', { bubbles: true }));

    fixture.detectChanges();

    expect(component.checked()).toBe(true);
    expect(emitted).toBe(true);
  });

  it('debe renderizar el input checkbox', () => {
    const fixture = TestBed.createComponent(SgfidmCheckboxComponent);
    fixture.detectChanges();
    const compiled = fixture.nativeElement as HTMLElement;
    const input = compiled.querySelector('input[type="checkbox"]');
    expect(input).toBeTruthy();
  });

  it('debe renderizar el input marcado cuando está seleccionado', () => {
    const fixture = TestBed.createComponent(SgfidmCheckboxComponent);
    fixture.componentRef.setInput('checked', true);
    fixture.detectChanges();

    const compiled = fixture.nativeElement as HTMLElement;
    const input = compiled.querySelector('input[type="checkbox"]') as HTMLInputElement;

    expect(input.checked).toBe(true);
  });

  it('debe aplicar clase disabled cuando está deshabilitado', () => {
    const fixture = TestBed.createComponent(SgfidmCheckboxComponent);
    fixture.componentRef.setInput('disabled', true);
    fixture.detectChanges();

    const compiled = fixture.nativeElement as HTMLElement;
    const container = compiled.querySelector('.sgfidm-checkbox');
    const input = compiled.querySelector('input[type="checkbox"]') as HTMLInputElement;

    expect(container?.classList.contains('sgfidm-checkbox--disabled')).toBe(true);
    expect(input.disabled).toBe(true);
  });

  it('debe mantener el input enfocable y asociado a la etiqueta visible', () => {
    const fixture = TestBed.createComponent(SgfidmCheckboxComponent);
    fixture.componentRef.setInput('label', 'Recordar este dispositivo');
    fixture.detectChanges();

    const compiled = fixture.nativeElement as HTMLElement;
    const label = compiled.querySelector('label');
    const input = compiled.querySelector('input[type="checkbox"]') as HTMLInputElement;
    const labelText = compiled.querySelector('.sgfidm-checkbox__label');

    expect(label?.contains(input)).toBe(true);
    expect(input.tabIndex).toBe(0);
    expect(input.getAttribute('aria-label')).toBe('Recordar este dispositivo');
    expect(labelText?.textContent?.trim()).toBe('Recordar este dispositivo');
  });
});
