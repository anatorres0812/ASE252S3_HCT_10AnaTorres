
import { ComponentFixture, TestBed } from '@angular/core/testing';
import { PromocionComponent } from './promocion';

describe('PromocionComponent', () => {

  let component: PromocionComponent;
  let fixture: ComponentFixture<PromocionComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [PromocionComponent]
    }).compileComponents();

    fixture = TestBed.createComponent(PromocionComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('debe crear el componente', () => {
    expect(component).toBeTruthy();
  });

  it('debe tener tres promociones', () => {
    expect(component.promociones.length).toBe(3);
  });

  it('todas las promociones deben tener información', () => {
    component.promociones.forEach(promo => {
      expect(promo.titulo.trim()).not.toBe('');
      expect(promo.descripcion.trim()).not.toBe('');
      expect(promo.beneficio.trim()).not.toBe('');
    });
  });

  it('debe mostrar las tres tarjetas', () => {
    const elemento: HTMLElement = fixture.nativeElement;
    expect(elemento.querySelectorAll('.promocion-card').length).toBe(3);
  });

  it('debe mostrar el nombre de ValExpress', () => {
    const elemento: HTMLElement = fixture.nativeElement;
    expect(elemento.textContent).toContain('VALEXPRESS');
  });

  it('debe tener enlaces para registrar envíos', () => {
    const elemento: HTMLElement = fixture.nativeElement;
    expect(elemento.querySelectorAll('a[href="#formulario-envio"]').length)
      .toBeGreaterThan(0);
  });

});
