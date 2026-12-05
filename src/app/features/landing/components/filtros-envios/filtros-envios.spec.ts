
import { ComponentFixture, TestBed } from '@angular/core/testing';
import { FiltrosEnviosComponent } from './filtros-envios';

describe('FiltrosEnviosComponent', () => {
  let component: FiltrosEnviosComponent;
  let fixture: ComponentFixture<FiltrosEnviosComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [FiltrosEnviosComponent]
    }).compileComponents();

    fixture = TestBed.createComponent(FiltrosEnviosComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('debe crear el componente', () => {
    expect(component).toBeTruthy();
  });

  it('debe inicializar los filtros vacíos', () => {
    expect(component.filtros.codigo).toBe('');
    expect(component.filtros.destinatario).toBe('');
    expect(component.filtros.estado).toBe('');
  });

  it('debe rechazar un DNI incorrecto', () => {
    component.filtros.tipoDocumento = 'DNI';
    component.filtros.documento = '12345';

    expect(component.validar()).toBeFalse();
  });

  it('debe aceptar un DNI de ocho dígitos', () => {
    component.filtros.tipoDocumento = 'DNI';
    component.filtros.documento = '12345678';

    expect(component.validar()).toBeTrue();
  });

  it('debe rechazar fechas incorrectas', () => {
    component.filtros.fechaDesde = '2026-12-20';
    component.filtros.fechaHasta = '2026-12-01';

    expect(component.validar()).toBeFalse();
  });

  it('debe limpiar los filtros', () => {
    component.filtros.codigo = 'VEX-00001';
    component.limpiarFiltros();

    expect(component.filtros.codigo).toBe('');
    expect(component.filtros.estado).toBe('');
  });

  it('debe emitir los filtros cuando son válidos', () => {
    spyOn(component.filtrar, 'emit');

    component.filtros.codigo = 'VEX-00001';
    component.aplicarFiltros();

    expect(component.filtrar.emit).toHaveBeenCalled();
  });
});
