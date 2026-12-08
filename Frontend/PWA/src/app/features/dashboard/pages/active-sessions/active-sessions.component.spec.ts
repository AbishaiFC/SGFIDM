import { TestBed } from '@angular/core/testing';
import { provideRouter } from '@angular/router';
import { SessionesActivasComponent } from './active-sessions.component';

describe('SessionesActivasComponent (CONF-07)', () => {
  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [SessionesActivasComponent],
      providers: [provideRouter([])],
    }).compileComponents();
  });

  it('debe confirmar el cierre de una sesión', () => {
    const fixture = TestBed.createComponent(SessionesActivasComponent);
    fixture.componentInstance.logout('SES-001');
    expect(fixture.componentInstance.confirmando()).toBe(true);
    fixture.componentInstance.confirmar();
    expect(fixture.componentInstance.info()).toContain('SES-001');
  });
});

