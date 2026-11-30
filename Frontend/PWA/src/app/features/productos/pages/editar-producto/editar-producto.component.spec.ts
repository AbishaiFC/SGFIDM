import { TestBed } from '@angular/core/testing';
import { provideRouter, Router } from '@angular/router';
import { EditarProductoComponent } from './editar-producto.component';

describe('EditarProductoComponent (PROD-04)', () => {
  let component: EditarProductoComponent;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [EditarProductoComponent],
      providers: [provideRouter([])],
    }).compileComponents();
    component = TestBed.createComponent(EditarProductoComponent).componentInstance;
  });

  it('debe crear el componente con el código de la ruta', () => {
    expect(component).toBeTruthy();
    expect(component.codigo).toBeTruthy();
  });

  it('debe volver al detalle al guardar', () => {
    const spy = vi.spyOn(TestBed.inject(Router), 'navigate').mockResolvedValue(true);
    component.guardar();
    expect(spy).toHaveBeenCalledWith(['/productos', component.codigo]);
  });
});
