import { TestBed } from '@angular/core/testing';
import { provideRouter } from '@angular/router';
import { SesionesActivasComponent } from './sesiones-activas.component';

describe('SesionesActivasComponent (CONF-07)', () => {
  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [SesionesActivasComponent],
      providers: [provideRouter([])],
    }).compileComponents();
  });

  it('debe confirmar el cierre de una sesión', () => {
    const fixture = TestBed.createComponent(SesionesActivasComponent);
    fixture.componentInstance.cerrarSesion('SES-001');
    expect(fixture.componentInstance.confirmando()).toBe(true);
    fixture.componentInstance.confirmar();
    expect(fixture.componentInstance.aviso()).toContain('SES-001');
  });
});
