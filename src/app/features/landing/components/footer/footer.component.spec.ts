
import { ComponentFixture, TestBed } from '@angular/core/testing';
import { FooterComponent } from './footer.component';

describe('FooterComponent', () => {

  let component: FooterComponent;
  let fixture: ComponentFixture<FooterComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [FooterComponent]
    }).compileComponents();

    fixture = TestBed.createComponent(FooterComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('debe crear el componente', () => {
    expect(component).toBeTruthy();
  });

  it('debe mostrar el nombre ValExpress', () => {
    const elemento: HTMLElement = fixture.nativeElement;
    expect(elemento.textContent).toContain('ValExpress');
  });

  it('debe mostrar los enlaces de navegación', () => {
    expect(component.enlaces.length).toBe(4);
  });

  it('debe mostrar los servicios', () => {
    expect(component.servicios.length).toBe(4);
  });

  it('debe obtener el año actual', () => {
    expect(component.anioActual).toBe(new Date().getFullYear());
  });

  it('debe tener un correo válido', () => {
    expect(component.correo).toMatch(/^[^\s@]+@[^\s@]+\.[^\s@]+$/);
  });

});
