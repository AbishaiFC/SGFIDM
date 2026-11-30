import { TestBed } from '@angular/core/testing';
import { SgfidmAvatarComponent } from './sgfidm-avatar.component';

describe('SgfidmAvatarComponent', () => {
  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [SgfidmAvatarComponent],
    }).compileComponents();
  });

  it('debe crear el componente', () => {
    const fixture = TestBed.createComponent(SgfidmAvatarComponent);
    expect(fixture.componentInstance).toBeTruthy();
  });

  it('debe tener valores por defecto correctos', () => {
    const fixture = TestBed.createComponent(SgfidmAvatarComponent);
    const component = fixture.componentInstance;
    expect(component.size()).toBe('md');
    expect(component.initials()).toBe('CM');
  });

  it('debe aplicar la variante visual según el size', () => {
    const fixture = TestBed.createComponent(SgfidmAvatarComponent);
    const avatar = fixture.nativeElement.querySelector('.sgfidm-avatar') as HTMLElement;

    fixture.componentRef.setInput('size', 'sm');
    fixture.detectChanges();
    expect(avatar.classList.contains('sgfidm-avatar--sm')).toBe(true);
    expect(avatar.classList.contains('sgfidm-avatar--md')).toBe(false);

    fixture.componentRef.setInput('size', 'md');
    fixture.detectChanges();
    expect(avatar.classList.contains('sgfidm-avatar--md')).toBe(true);
    expect(avatar.classList.contains('sgfidm-avatar--sm')).toBe(false);
  });

  it('debe soportar ambos tamaños: sm y md', () => {
    const fixture = TestBed.createComponent(SgfidmAvatarComponent);
    const component = fixture.componentInstance;

    const sizes: Array<'sm' | 'md'> = ['sm', 'md'];
    sizes.forEach((s) => {
      fixture.componentRef.setInput('size', s);
      expect(component.size()).toBe(s);
    });
  });

  it('debe renderizar el avatar con las iniciales', () => {
    const fixture = TestBed.createComponent(SgfidmAvatarComponent);
    fixture.componentRef.setInput('initials', 'AM');
    fixture.detectChanges();

    const compiled = fixture.nativeElement as HTMLElement;
    const avatar = compiled.querySelector('.sgfidm-avatar');

    expect(avatar).toBeTruthy();
    expect(avatar?.textContent).toContain('AM');
  });

  it('debe aplicar el color de fondo primary y texto on-primary', () => {
    const fixture = TestBed.createComponent(SgfidmAvatarComponent);
    fixture.detectChanges();

    const compiled = fixture.nativeElement as HTMLElement;
    const avatar = compiled.querySelector('.sgfidm-avatar') as HTMLElement;

    expect(avatar.classList.contains('sgfidm-avatar')).toBe(true);
    expect(avatar.classList.contains('sgfidm-avatar--md')).toBe(true);
  });

  it('debe ocultar iniciales decorativas de tecnologías de asistencia', () => {
    const fixture = TestBed.createComponent(SgfidmAvatarComponent);
    fixture.detectChanges();

    const avatar = fixture.nativeElement.querySelector('.sgfidm-avatar') as HTMLElement;

    expect(avatar.getAttribute('aria-hidden')).toBe('true');
    expect(avatar.hasAttribute('aria-label')).toBe(false);
    expect(avatar.hasAttribute('role')).toBe(false);
  });

  it('debe exponer el nombre accesible cuando identifica a una persona', () => {
    const fixture = TestBed.createComponent(SgfidmAvatarComponent);
    fixture.componentRef.setInput('ariaLabel', 'Carla Méndez');
    fixture.detectChanges();

    const avatar = fixture.nativeElement.querySelector('.sgfidm-avatar') as HTMLElement;

    expect(avatar.getAttribute('role')).toBe('img');
    expect(avatar.getAttribute('aria-label')).toBe('Carla Méndez');
    expect(avatar.hasAttribute('aria-hidden')).toBe(false);
  });
});
