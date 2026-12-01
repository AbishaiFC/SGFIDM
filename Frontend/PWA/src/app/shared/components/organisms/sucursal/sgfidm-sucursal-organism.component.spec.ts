import { ComponentFixture, TestBed } from '@angular/core/testing';
import { By } from '@angular/platform-browser';
import {
  BranchDto,
  SgfidmSucursalOrganismComponent,
} from './sgfidm-sucursal-organism.component';

describe('SgfidmSucursalOrganismComponent', () => {
  let fixture: ComponentFixture<SgfidmSucursalOrganismComponent>;
  let component: SgfidmSucursalOrganismComponent;

  const branches: BranchDto[] = [
    { id: 'S-001', name: 'Sucursal Centro', address: 'Calle Feria 123', status: 'activa' },
    { id: 'S-002', name: 'Sucursal Sur', address: 'Avenida Sol' },
    { id: 'S-003', name: 'Sucursal Norte', status: 'archivada' },
  ];

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [SgfidmSucursalOrganismComponent],
    }).compileComponents();

    fixture = TestBed.createComponent(SgfidmSucursalOrganismComponent);
    component = fixture.componentInstance;
    fixture.componentRef.setInput('branches', branches);
    fixture.detectChanges();
  });

  it('should render the title', () => {
    const title = fixture.debugElement.query(By.css('.sgfidm-sucursal-organism__title'));
    expect(title.nativeElement.textContent).toContain('Sucursales');
  });

  it('should render indicators', () => {
    const cards = fixture.debugElement.queryAll(By.css('sgfidm-indicator-card'));
    expect(cards.length).toBe(2);
    expect(cards[0].nativeElement.textContent).toContain('TOTAL DE SUCURSALES');
  });

  it('should count active branches correctly (default status)', () => {
    expect(component.activeBranches.length).toBe(2);
  });

  it('should render branch items', () => {
    const items = fixture.debugElement.queryAll(By.css('.sgfidm-sucursal-organism__item'));
    expect(items.length).toBe(3);
  });

  it('should emit the branch detail action on click', () => {
    let emitted: { branch: BranchDto; actionType: string } | undefined;
    component.action.subscribe((event) => (emitted = event));
    const items = fixture.debugElement.queryAll(By.css('.sgfidm-sucursal-organism__item'));
    items[0].triggerEventHandler('click', null);
    expect(emitted?.actionType).toBe('detalle');
    expect(emitted?.branch.id).toBe('S-001');
  });

  it('should show empty state when there are no branches', () => {
    fixture.componentRef.setInput('branches', []);
    fixture.detectChanges();
    const empty = fixture.debugElement.query(By.css('.sgfidm-sucursal-organism__empty'));
    expect(empty).toBeTruthy();
  });
});
