
import { ComponentFixture, TestBed } from '@angular/core/testing';
import { NosotrosComponent } from './nosotros.component';

describe('NosotrosComponent', () => {

  let component: NosotrosComponent;
  let fixture: ComponentFixture<NosotrosComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [NosotrosComponent]
    }).compileComponents();

    fixture = TestBed.createComponent(NosotrosComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('debe crear el componente', () => {
    expect(component).toBeTruthy();
  });

  it('debe mostrar ValExpress', () => {
    const elemento: HTMLElement = fixture.nativeElement;
    expect(elemento.textContent).toContain('ValExpress');
  });

  it('debe tener cuatro valores empresariales', () => {
    expect(component.valores.length).toBe(4);
  });

  it('debe tener cuatro características', () => {
    expect(component.caracteristicas.length).toBe(4);
  });

  it('debe mostrar la misión', () => {
    const elemento: HTMLElement = fixture.nativeElement;
    expect(elemento.textContent).toContain('Nuestra misión');
  });

  it('debe mostrar la visión', () => {
    const elemento: HTMLElement = fixture.nativeElement;
    expect(elemento.textContent).toContain('Nuestra visión');
  });

  it('debe mostrar los valores en pantalla', () => {
    const elemento: HTMLElement = fixture.nativeElement;
    expect(elemento.querySelectorAll('.valor-card').length).toBe(4);
  });

});
