import { TestBed } from '@angular/core/testing';
import { provideRouter, Router } from '@angular/router';
import { EditarProductoComponent } from './edit-product.component';

describe('EditarProductoComponent (PROD-04)', () => {
  let component: EditarProductoComponent;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [EditarProductoComponent],
      providers: [provideRouter([])],
    }).compileComponents();
    component = TestBed.createComponent(EditarProductoComponent).componentInstance;
  });

  it('debe crear el componente con el código de la route', () => {
    expect(component).toBeTruthy();
    expect(component.code).toBeTruthy();
  });

  it('debe volver al detail al guardar', () => {
    const spy = vi.spyOn(TestBed.inject(Router), 'navigate').mockResolvedValue(true);
    component.guardar();
    expect(spy).toHaveBeenCalledWith(['/products', component.code]);
  });
});


