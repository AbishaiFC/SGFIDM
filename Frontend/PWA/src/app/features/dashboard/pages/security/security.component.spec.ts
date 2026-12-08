import { TestBed } from '@angular/core/testing';
import { provideRouter, Router } from '@angular/router';
import { SeguridadConfigComponent } from './security.component';

describe('SeguridadConfigComponent (CONF-04)', () => {
  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [SeguridadConfigComponent],
      providers: [provideRouter([])],
    }).compileComponents();
  });

  it('debe renderizar la vista', () => {
    const fixture = TestBed.createComponent(SeguridadConfigComponent);
    fixture.detectChanges();
    expect((fixture.nativeElement as HTMLElement).querySelector('h1')?.textContent).toContain('Seguridad');
  });

  it('debe navegar a Sessiones activas', () => {
    const fixture = TestBed.createComponent(SeguridadConfigComponent);
    const spy = vi.spyOn(TestBed.inject(Router), 'navigate').mockResolvedValue(true);
    fixture.componentInstance.Sessiones();
    expect(spy).toHaveBeenCalledWith(['/dashboard/settings/Sessiones']);
  });
});


