import { ComponentFixture, TestBed } from '@angular/core/testing';
import { Router } from '@angular/router';
import { RouterTestingModule } from '@angular/router/testing';
import { vi } from 'vitest';
import { ReportecashComponent } from './cash-report.component';

describe('ReportecashComponent (REP-04 Solo)', () => {
  let fixture: ComponentFixture<ReportecashComponent>;
  let component: ReportecashComponent;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [
        ReportecashComponent,
        RouterTestingModule.withRoutes([{ path: 'reports', component: ReportecashComponent }]),
      ],
    }).compileComponents();

    fixture = TestBed.createComponent(ReportecashComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should render the canonical cash report', () => {
    const text = fixture.debugElement.nativeElement.textContent;
    expect(component).toBeTruthy();
    expect(text).toContain('PANTALLA REP-04 · REPORTE DE cash · SOLO CONSULTA');
    expect(text).toContain('CONTEXTO DE LA CONSULTA');
    expect(text).toContain('SessionES CERRADAS');
    expect(text).toContain('−$340.00');
    expect(text).toContain('DESGLOSE POR branch');
    expect(text).toContain('SessionES DEL PERIODO');
    expect(text).toContain('CAJ-018');
    expect(text).toContain('Faltante');
    expect(text).toContain('MOVIMIENTOS DEL PERIODO');
    expect(text).toContain('MOVC-0107');
    expect(fixture.debugElement.nativeElement.querySelectorAll('sgfidm-indicator-card')).toHaveLength(7);
  });

  it('should navigate to the session detail (CAJ-08)', () => {
    const spy = vi.spyOn(TestBed.inject(Router), 'navigate').mockResolvedValue(true);
    component.verSession('CAJ-018');
    expect(spy).toHaveBeenCalledWith(['/cash/Sessiones', 'CAJ-018']);
    spy.mockRestore();
  });

  it('should return to the reports center', () => {
    const spy = vi.spyOn(TestBed.inject(Router), 'navigate').mockResolvedValue(true);
    component.volver();
    expect(spy).toHaveBeenCalledWith(['/reports']);
    spy.mockRestore();
  });
});


