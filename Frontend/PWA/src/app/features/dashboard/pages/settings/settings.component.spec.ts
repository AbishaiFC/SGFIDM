import { ComponentFixture, TestBed } from '@angular/core/testing';
import { By } from '@angular/platform-browser';
import { Router } from '@angular/router';
import { RouterTestingModule } from '@angular/router/testing';
import { vi } from 'vitest';
import { SettingsComponent } from './settings.component';

describe('SettingsComponent (CONF-01)', () => {
  let fixture: ComponentFixture<SettingsComponent>;
  let component: SettingsComponent;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [
        SettingsComponent,
        RouterTestingModule.withRoutes([
          { path: 'dashboard/settings/my-profile', component: SettingsComponent },
        ]),
      ],
    }).compileComponents();

    fixture = TestBed.createComponent(SettingsComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });

  it('should render the canonical configuration rows', () => {
    const text = fixture.debugElement.nativeElement.textContent;
    expect(text).toContain('Configuración');
    expect(text).toContain('Administra tu business, la seguridad y los métodos de pago.');
    expect(text).toContain('business');
    expect(text).toContain('Seguridad');
    expect(text).toContain('Métodos de pago');
    expect(text).toContain('Categorías de productos');
    expect(text).toContain('Categorías financieras');
    expect(text).toContain('Preferencias de notificaciones');
    expect(text).toContain('Mi perfil');
    expect(text).toContain('Auditoría');
    expect(fixture.debugElement.queryAll(By.css('.configuracion-row')).length).toBe(10);
  });

  it('should render all Abrir buttons enabled', () => {
    const botones = fixture.debugElement.queryAll(By.css('sgfidm-button button'));
    expect(botones).toHaveLength(10);
    expect(botones.every((b) => !b.nativeElement.disabled)).toBe(true);
  });

  it('should navigate to Mi perfil from its row', () => {
    const spy = vi.spyOn(TestBed.inject(Router), 'navigateByUrl').mockResolvedValue(true);
    component.open(component.opciones[6]);
    expect(spy).toHaveBeenCalledWith('/dashboard/settings/my-profile');
    spy.mockRestore();
  });

  it('should link business to the business configuration page', () => {
    const spy = vi.spyOn(TestBed.inject(Router), 'navigateByUrl').mockResolvedValue(true);
    component.open(component.opciones[0]);
    expect(spy).toHaveBeenCalledWith('/home/configurar');
    spy.mockRestore();
  });

  it('should link Seguridad to its configuration page', () => {
    const spy = vi.spyOn(TestBed.inject(Router), 'navigateByUrl').mockResolvedValue(true);
    component.open(component.opciones[1]);
    expect(spy).toHaveBeenCalledWith('/dashboard/settings/security');
    spy.mockRestore();
  });

  it('should show a ToDo notice for options without a route', () => {
    component.open({ id: 'CONF-09', title: 'Cambiar mode', description: '' });
    fixture.detectChanges();
    expect(component.info()).toContain('CONF-09');
    expect(fixture.debugElement.nativeElement.textContent).toContain('pendiente de implementar');
  });
});


