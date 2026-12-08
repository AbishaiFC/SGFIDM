import { ComponentFixture, TestBed } from '@angular/core/testing';
import { SgfidmRowTableComponent } from './sgfidm-row-table.component';
import { By } from '@angular/platform-browser';
import { Component } from '@angular/core';

@Component({
  standalone: true,
  imports: [SgfidmRowTableComponent],
  template: `
    <sgfidm-row-table [variant]="'even'">
      <span class="slot-content">Contenido proyectado</span>
    </sgfidm-row-table>
  `,
})
class TestHostComponent {}

describe('SgfidmRowTableComponent', () => {
  let fixture: ComponentFixture<SgfidmRowTableComponent>;
  let component: SgfidmRowTableComponent;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [SgfidmRowTableComponent],
    }).compileComponents();

    fixture = TestBed.createComponent(SgfidmRowTableComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('debe crear el componente', () => {
    expect(component).toBeTruthy();
  });

  it('debe renderizar el slot de contenido', () => {
    const host = TestBed.createComponent(TestHostComponent);
    host.detectChanges();
    const slotContent = host.debugElement.query(By.css('.slot-content'));
    expect(slotContent).toBeTruthy();
    expect(slotContent.nativeElement.textContent).toContain('Contenido proyectado');
  });

  it('debe aplicar variante odd por defecto', () => {
    const row = fixture.debugElement.query(By.css('.sgfidm-row-table'));
    expect(row.nativeElement.classList.contains('sgfidm-row-table--even')).toBe(false);
  });

  it('debe aplicar clase even cuando la variante es even', () => {
    fixture.componentRef.setInput('variant', 'even');
    fixture.detectChanges();
    const row = fixture.debugElement.query(By.css('.sgfidm-row-table'));
    expect(row.nativeElement.classList.contains('sgfidm-row-table--even')).toBe(true);
  });

  it('debe aplicar clase selected cuando está seleccionada', () => {
    fixture.componentRef.setInput('selected', true);
    fixture.detectChanges();
    const row = fixture.debugElement.query(By.css('.sgfidm-row-table'));
    expect(row.nativeElement.classList.contains('sgfidm-row-table--selected')).toBe(true);
  });

  it('debe aplicar clase disabled cuando está deshabilitada', () => {
    fixture.componentRef.setInput('disabled', true);
    fixture.detectChanges();
    const row = fixture.debugElement.query(By.css('.sgfidm-row-table'));
    expect(row.nativeElement.classList.contains('sgfidm-row-table--disabled')).toBe(true);
  });
});