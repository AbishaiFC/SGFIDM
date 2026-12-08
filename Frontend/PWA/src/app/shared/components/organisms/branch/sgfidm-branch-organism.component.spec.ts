import { ComponentFixture, TestBed } from '@angular/core/testing';
import { By } from '@angular/platform-browser';
import { SgfidmbranchOrganismComponent, branchDTO } from './sgfidm-branch-organism.component';

describe('SgfidmbranchOrganismComponent', () => {
  let fixture: ComponentFixture<SgfidmbranchOrganismComponent>;
  let component: SgfidmbranchOrganismComponent;

  const sample: branchDTO[] = [
    { id: 'S-001', name: 'branch Centro', direction: 'Calle Feria 123', status: 'activa' },
    { id: 'S-002', name: 'branch Sur', direction: 'Avenida Sol' },
    { id: 'S-003', name: 'branch Norte', status: 'archivada' },
  ];

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [SgfidmbranchOrganismComponent],
    }).compileComponents();

    fixture = TestBed.createComponent(SgfidmbranchOrganismComponent);
    component = fixture.componentInstance;
    fixture.componentRef.setInput('branches', sample);
    fixture.detectChanges();
  });

  it('should render the title', () => {
    const title = fixture.debugElement.query(By.css('.sgfidm-branch-organism__title'));
    expect(title.nativeElement.textContent).toContain('branches');
  });

  it('should render indicators', () => {
    const cards = fixture.debugElement.queryAll(By.css('sgfidm-indicator-card'));
    expect(cards.length).toBe(2);
    expect(cards[0].nativeElement.textContent).toContain('TOTAL DE branchES');
  });

  it('should count activas correctly (default status)', () => {
    expect(component.activeBranches.length).toBe(2); // branch Centro + branch Sur
  });

  it('should render branch items', () => {
    const items = fixture.debugElement.queryAll(By.css('.sgfidm-branch-organism__item'));
    expect(items.length).toBe(3);
  });

  it('should emit action detail on click', () => {
    let emitted: { branch: branchDTO; type: string } | undefined;
    component.action.subscribe((e) => (emitted = e));
    const items = fixture.debugElement.queryAll(By.css('.sgfidm-branch-organism__item'));
    items[0].triggerEventHandler('click', null);
    expect(emitted?.type).toBe('detail');
    expect(emitted?.branch.id).toBe('S-001');
  });

  it('should show empty state when no branches', () => {
    fixture.componentRef.setInput('branches', []);
    fixture.detectChanges();
    const empty = fixture.debugElement.query(By.css('.sgfidm-branch-organism__empty'));
    expect(empty).toBeTruthy();
  });
});

