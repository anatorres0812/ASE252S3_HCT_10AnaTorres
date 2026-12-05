
import { ComponentFixture, TestBed } from '@angular/core/testing';
import { ProductosComponent } from './productos.component';

describe('ProductosComponent', () => {

  let component: ProductosComponent;
  let fixture: ComponentFixture<ProductosComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [ProductosComponent]
    }).compileComponents();

    fixture = TestBed.createComponent(ProductosComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('debe crear el componente', () => {
    expect(component).toBeTruthy();
  });

  it('debe mostrar el nombre de la sección', () => {
    const elemento: HTMLElement = fixture.nativeElement;
    expect(elemento.textContent).toContain('Nuestros servicios');
  });

  it('debe mostrar cuatro servicios', () => {
    expect(component.servicios.length).toBe(4);
  });

  it('debe incluir los cuatro tipos de servicio', () => {
    expect(component.servicios.map(s => s.tipo)).toEqual([
      'ESTANDAR',
      'EXPRESS',
      'PRIORITARIO',
      'SEGUIMIENTO'
    ]);
  });

  it('todos los servicios deben tener título y descripción', () => {
    component.servicios.forEach(servicio => {
      expect(servicio.titulo.trim()).not.toBe('');
      expect(servicio.descripcion.trim()).not.toBe('');
    });
  });

  it('debe mostrar las cuatro tarjetas', () => {
    const elemento: HTMLElement = fixture.nativeElement;
    expect(elemento.querySelectorAll('.servicio-card').length).toBe(4);
  });

  it('debe mostrar el botón de registro', () => {
    const elemento: HTMLElement = fixture.nativeElement;
    expect(elemento.querySelector('a[href="#formulario-envio"]'))
      .toBeTruthy();
  });

});
