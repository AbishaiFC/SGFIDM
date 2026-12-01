import { ComponentFixture, TestBed } from '@angular/core/testing';
import { By } from '@angular/platform-browser';
import {
  AlertDto,
  SgfidmAlertasOrganismComponent,
} from './sgfidm-alertas-organism.component';

describe('SgfidmAlertasOrganismComponent', () => {
  let fixture: ComponentFixture<SgfidmAlertasOrganismComponent>;
  let component: SgfidmAlertasOrganismComponent;

  const alerts: AlertDto[] = [
    { id: 'AL-001', status: 'alta', message: 'Caja con diferencia en el cierre (-$120).' },
    { id: 'AL-002', status: 'media', message: 'Tu invitación de empleado expira en 24 h.' },
    { id: 'AL-003', status: 'baja', message: '2 productos sin costo registrado.' },
  ];

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [SgfidmAlertasOrganismComponent],
    }).compileComponents();

    fixture = TestBed.createComponent(SgfidmAlertasOrganismComponent);
    component = fixture.componentInstance;
    fixture.componentRef.setInput('alerts', alerts);
    fixture.detectChanges();
  });

  it('should render the title', () => {
    const title = fixture.debugElement.query(By.css('.sgfidm-alertas-organism__title'));
    expect(title.nativeElement.textContent).toContain('Alertas');
  });

  it('should render one notification per alert', () => {
    const notifications = fixture.debugElement.queryAll(By.css('sgfidm-notification'));
    expect(notifications.length).toBe(3);
  });

  it('should count high-priority alerts correctly', () => {
    expect(component.highAlerts.length).toBe(2);
  });

  it('should emit the selected alert on notification click', () => {
    let selectedAlert: AlertDto | undefined;
    component.detail.subscribe((alert) => (selectedAlert = alert));
    const items = fixture.debugElement.queryAll(By.css('.sgfidm-alertas-organism__item'));
    items[0].triggerEventHandler('click', null);
    expect(selectedAlert?.id).toBe('AL-001');
  });

  it('should show empty state when there are no alerts', () => {
    fixture.componentRef.setInput('alerts', []);
    fixture.detectChanges();
    const empty = fixture.debugElement.query(By.css('.sgfidm-alertas-organism__empty'));
    expect(empty).toBeTruthy();
  });
});
