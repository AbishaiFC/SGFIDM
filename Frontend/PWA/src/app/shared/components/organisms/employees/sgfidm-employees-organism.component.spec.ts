import { ComponentFixture, TestBed } from '@angular/core/testing';
import { By } from '@angular/platform-browser';
import { SgfidmEmpleadosOrganismComponent, EmpleadoDto } from './sgfidm-employees-organism.component';

describe('SgfidmEmpleadosOrganismComponent', () => {
  let fixture: ComponentFixture<SgfidmEmpleadosOrganismComponent>;
  let component: SgfidmEmpleadosOrganismComponent;

  const sample: EmpleadoDto[] = [
    { id: 'E-001', name: 'Juan Pérez', rol: 'Administrador', status: 'activo' },
    { id: 'E-002', name: 'Ana Gómez', rol: 'Cajero' },
  ];

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [SgfidmEmpleadosOrganismComponent],
    }).compileComponents();

    fixture = TestBed.createComponent(SgfidmEmpleadosOrganismComponent);
    component = fixture.componentInstance;
    fixture.componentRef.setInput('employees', sample);
    fixture.detectChanges();
  });

  it('should render the title', () => {
    const title = fixture.debugElement.query(By.css('.sgfidm-employees-organism__title'));
    expect(title.nativeElement.textContent).toContain('Empleados');
  });

  it('should render indicator cards', () => {
    const cards = fixture.debugElement.queryAll(By.css('sgfidm-indicator-card'));
    expect(cards.length).toBe(2);
  });

  it('should compute totalEmpleados correctly', () => {
    expect(component.totalEmpleados).toBe('2');
  });

  it('should emit action detail on item click', () => {
    let emitted: { employee: EmpleadoDto; type: string } | undefined;
    component.action.subscribe((e) => (emitted = e));
    const items = fixture.debugElement.queryAll(By.css('.sgfidm-employees-organism__item'));
    items[0].triggerEventHandler('click', null);
    expect(emitted?.type).toBe('detail');
    expect(emitted?.employee.id).toBe('E-001');
  });

  it('should render empty state when no employees', () => {
    fixture.componentRef.setInput('employees', []);
    fixture.detectChanges();
    const empty = fixture.debugElement.query(By.css('sgfidm-empty-state'));
    expect(empty).toBeTruthy();
  });
});

