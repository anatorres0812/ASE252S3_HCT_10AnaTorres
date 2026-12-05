
import { ComponentFixture, TestBed } from '@angular/core/testing';
import { NavbarComponent } from './navbar.component';

describe('NavbarComponent', () => {

  let component: NavbarComponent;
  let fixture: ComponentFixture<NavbarComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [NavbarComponent]
    }).compileComponents();

    fixture = TestBed.createComponent(NavbarComponent);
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

  it('debe tener cuatro enlaces de navegación', () => {
    expect(component.enlaces.length).toBe(4);
  });

  it('debe abrir el menú', () => {
    component.alternarMenu();
    expect(component.menuAbierto).toBeTrue();
  });

  it('debe cerrar el menú', () => {
    component.menuAbierto = true;
    component.cerrarMenu();
    expect(component.menuAbierto).toBeFalse();
  });

  it('debe tener el enlace de registro', () => {
    const elemento: HTMLElement = fixture.nativeElement;
    expect(elemento.querySelector('a[href="#formulario-envio"]'))
      .toBeTruthy();
  });

});
