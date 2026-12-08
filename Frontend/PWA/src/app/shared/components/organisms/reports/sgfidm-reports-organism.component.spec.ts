import { ComponentFixture, TestBed } from '@angular/core/testing';
import { By } from '@angular/platform-browser';
import { SgfidmReportesOrganismComponent, ReportDTO } from './sgfidm-reports-organism.component';

describe('SgfidmReportesOrganismComponent', () => {
  let fixture: ComponentFixture<SgfidmReportesOrganismComponent>;
  let component: SgfidmReportesOrganismComponent;

  const sample: ReportDTO[] = [
    { id: 'R-001', name: 'Reporte de ventas', description: 'Ventas por período', exportadores: ['xlsx', 'csv'] },
    { id: 'R-002', name: 'Reporte de inventario', description: 'Stock por producto', exportadores: ['csv'] },
  ];

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [SgfidmReportesOrganismComponent],
    }).compileComponents();

    fixture = TestBed.createComponent(SgfidmReportesOrganismComponent);
    component = fixture.componentInstance;
    fixture.componentRef.setInput('reports', sample);
    fixture.detectChanges();
  });

  it('should render the title', () => {
    const title = fixture.debugElement.query(By.css('.sgfidm-reports-organism__title'));
    expect(title.nativeElement.textContent).toContain('Reportes');
  });

  it('should render indicator cards', () => {
    const cards = fixture.debugElement.queryAll(By.css('sgfidm-indicator-card'));
    expect(cards.length).toBe(2);
  });

  it('should compute totalReports and xlsxCount', () => {
    expect(component.totalReports).toBe('2');
    expect(component.xlsxCount).toBe('1');
  });

  it('should emit action consultar on report click', () => {
    let emitted: { reporte: ReportDTO; type: string } | undefined;
    component.action.subscribe((e) => (emitted = e));
    const items = fixture.debugElement.queryAll(By.css('.sgfidm-reports-organism__item'));
    items[0].triggerEventHandler('click', null);
    expect(emitted?.type).toBe('consultar');
    expect(emitted?.reporte.id).toBe('R-001');
  });

  it('should render export buttons for reports with exportadores', () => {
    const btns = fixture.debugElement.queryAll(By.css('.sgfidm-reports-organism__actions sgfidm-button'));
    expect(btns.length).toBe(3); // XLSX + CSV (R-001) + CSV (R-002)
  });

  it('should render empty state when no reports', () => {
    fixture.componentRef.setInput('reports', []);
    fixture.detectChanges();
    const empty = fixture.debugElement.query(By.css('.sgfidm-reports-organism__empty'));
    expect(empty).toBeTruthy();
  });
});

