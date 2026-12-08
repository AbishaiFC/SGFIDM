import { ComponentFixture, TestBed } from '@angular/core/testing';
import { By } from '@angular/platform-browser';
import { SgfidmP4confirmationDestructivaComponent } from './sgfidm-p4-destructive-confirmation.component';
import { SharedModule } from '../../../../shared.module';

describe('SgfidmP4confirmationDestructivaComponent', () => {
  let component: SgfidmP4confirmationDestructivaComponent;
  let fixture: ComponentFixture<SgfidmP4confirmationDestructivaComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [SgfidmP4confirmationDestructivaComponent, SharedModule],
    }).compileComponents();

    fixture = TestBed.createComponent(SgfidmP4confirmationDestructivaComponent);
    component = fixture.componentInstance;
    fixture.componentRef.setInput('title', '¿Eliminar producto?');
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });

  it('should render title via dialog', () => {
    const dialog = fixture.debugElement.query(By.css('.sgfidm-dialog'));
    expect(dialog).toBeTruthy();
    expect(dialog.nativeElement.textContent).toContain('¿Eliminar producto?');
  });

  it('should emit confirm on dialog confirm click', () => {
    let confirmed = false;
    component.confirm.subscribe(() => (confirmed = true));
    const dialog = fixture.debugElement.query(By.css('.sgfidm-dialog'));
    const confirmBtn = dialog.nativeElement.querySelectorAll('sgfidm-button')[1];
    confirmBtn.dispatchEvent(new Event('click', { bubbles: true }));
    fixture.detectChanges();
    expect(confirmed).toBeTruthy();
  });
});

