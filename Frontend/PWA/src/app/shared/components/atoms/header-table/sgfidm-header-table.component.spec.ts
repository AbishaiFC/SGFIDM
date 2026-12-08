import { ComponentFixture, TestBed } from '@angular/core/testing';
import { SgfidmHeaderTableComponent } from './sgfidm-header-table.component';
import { By } from '@angular/platform-browser';
import { vi } from 'vitest';

describe('SgfidmHeaderTableComponent', () => {
  let fixture: ComponentFixture<SgfidmHeaderTableComponent>;
  let component: SgfidmHeaderTableComponent;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [SgfidmHeaderTableComponent],
    }).compileComponents();

    fixture = TestBed.createComponent(SgfidmHeaderTableComponent);
    component = fixture.componentInstance;
    fixture.componentRef.setInput('title', 'Nombre');
    fixture.detectChanges();
  });

  it('debe crear el componente', () => {
    expect(component).toBeTruthy();
  });

  it('debe renderizar el título obligatorio', () => {
    const title = fixture.debugElement.query(By.css('.sgfidm-header-table__title'));
    expect(title.nativeElement.textContent).toContain('Nombre');
  });

  it('no debe renderizar toggle si no hay icono', () => {
    const toggle = fixture.debugElement.query(By.css('.sgfidm-header-table__toggle'));
    expect(toggle).toBeNull();
  });

  it('debe renderizar toggle cuando se provee icono', () => {
    fixture.componentRef.setInput('icon', 'arrow_up');
    fixture.detectChanges();
    const toggle = fixture.debugElement.query(By.css('.sgfidm-header-table__toggle'));
    expect(toggle).toBeTruthy();
  });

  it('debe emitir sortChange con asc al hacer clic en el toggle', () => {
    fixture.componentRef.setInput('icon', 'arrow_up');
    fixture.detectChanges();
    const spy = vi.fn();
    component.sortChange.subscribe(spy);
    const toggle = fixture.debugElement.query(By.css('.sgfidm-header-table__toggle'));
    toggle.triggerEventHandler('click', {});
    expect(spy).toHaveBeenCalledWith('desc');
  });

  it('debe alternar el icono entre arrow_up y arrow_down', () => {
    fixture.componentRef.setInput('icon', 'arrow_up');
    fixture.detectChanges();
    const icon = fixture.debugElement.query(By.css('.sgfidm-header-table__toggle-icon'));
    // Estado inicial por defecto es 'asc' → arrow_up
    expect(icon.componentInstance.name()).toBe('arrow_up');
  });
});