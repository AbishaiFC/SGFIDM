import { TestBed } from '@angular/core/testing';
import { provideRouter, Router } from '@angular/router';
import { NotificacionesComponent } from './notificaciones.component';

describe('NotificacionesComponent (NOT-01)', () => {
  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [NotificacionesComponent],
      providers: [provideRouter([])],
    }).compileComponents();
  });

  it('debe listar las notificaciones', () => {
    const fixture = TestBed.createComponent(NotificacionesComponent);
    fixture.detectChanges();
    const el = fixture.nativeElement as HTMLElement;
    expect(el.querySelector('h1')?.textContent).toContain('Notificaciones');
    expect(el.querySelectorAll('.notificaciones-page__fila')).toHaveLength(3);
  });

  it('debe abrir el detalle y las preferencias', () => {
    const fixture = TestBed.createComponent(NotificacionesComponent);
    const spy = vi.spyOn(TestBed.inject(Router), 'navigate').mockResolvedValue(true);
    fixture.componentInstance.abrir('NOT-101');
    expect(spy).toHaveBeenCalledWith(['/notificaciones', 'NOT-101']);
    fixture.componentInstance.preferencias();
    expect(spy).toHaveBeenCalledWith(['/dashboard/configuracion/notificaciones']);
  });
});
