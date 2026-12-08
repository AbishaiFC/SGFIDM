import { TestBed } from '@angular/core/testing';
import { provideRouter, Router } from '@angular/router';
import { branchesComponent } from './branches.component';

describe('branchesComponent (SUC-01)', () => {
  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [branchesComponent],
      providers: [provideRouter([])],
    }).compileComponents();
  });

  it('debe listar branches', () => {
    const fixture = TestBed.createComponent(branchesComponent);
    fixture.detectChanges();
    expect((fixture.nativeElement as HTMLElement).querySelector('h1')?.textContent).toContain('branches');
  });

  it('debe navegar a detail, registro y selección', () => {
    const fixture = TestBed.createComponent(branchesComponent);
    const spy = vi.spyOn(TestBed.inject(Router), 'navigate').mockResolvedValue(true);
    fixture.componentInstance.ver('SUC-001');
    expect(spy).toHaveBeenCalledWith(['/branches', 'SUC-001']);
    fixture.componentInstance.registrar();
    expect(spy).toHaveBeenCalledWith(['/branches/registrar']);
    fixture.componentInstance.seleccionar();
    expect(spy).toHaveBeenCalledWith(['/dashboard/select-branch']);
  });
});


