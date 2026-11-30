import { TestBed } from '@angular/core/testing';
import { provideRouter, Router } from '@angular/router';
import { NuevaCategoriaComponent } from './nueva-categoria.component';

describe('NuevaCategoriaComponent (PROD-05a)', () => {
  let component: NuevaCategoriaComponent;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [NuevaCategoriaComponent],
      providers: [provideRouter([])],
    }).compileComponents();
    component = TestBed.createComponent(NuevaCategoriaComponent).componentInstance;
  });

  it('debe crear el componente', () => {
    expect(component).toBeTruthy();
  });

  it('debe volver al listado al crear', () => {
    const spy = vi.spyOn(TestBed.inject(Router), 'navigate').mockResolvedValue(true);
    component.nombre.set('Bebidas frías');
    component.guardar();
    expect(spy).toHaveBeenCalledWith(['/productos/categorias']);
  });
});
