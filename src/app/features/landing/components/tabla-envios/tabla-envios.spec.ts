
import { ComponentFixture, TestBed } from '@angular/core/testing';
import { TablaEnviosComponent } from './tabla-envios';

describe('TablaEnviosComponent', () => {

  let component: TablaEnviosComponent;
  let fixture: ComponentFixture<TablaEnviosComponent>;

  beforeEach(async () => {
    localStorage.removeItem('valexpress_envios');

    await TestBed.configureTestingModule({
      imports: [TablaEnviosComponent]
    }).compileComponents();

    fixture = TestBed.createComponent(TablaEnviosComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('debe crear el componente', () => {
    expect(component).toBeTruthy();
  });

  it('debe cargar diez envíos iniciales', () => {
    expect(component.envios.length).toBe(10);
  });

  it('debe generar códigos únicos', () => {
    const codigos = component.envios.map(e => e.codigo);
    expect(new Set(codigos).size).toBe(codigos.length);
  });

  it('debe mostrar diez envíos activos', () => {
    expect(component.totalActivos).toBe(10);
  });

  it('debe buscar por código', () => {
    component.busqueda = 'VE-20260001';
    expect(component.enviosFiltrados.length).toBe(1);
  });

  it('debe buscar por destinatario', () => {
    component.busqueda = 'Ana Torres';
    expect(component.enviosFiltrados.length).toBe(1);
  });

  it('debe filtrar por estado', () => {
    component.filtroEstado = 'Entregado';

    expect(component.enviosFiltrados.every(
      e => e.estado === 'Entregado'
    )).toBeTrue();
  });

  it('debe filtrar por departamento', () => {
    component.filtroDepartamento = 'Lima';

    expect(component.enviosFiltrados.every(
      e => e.departamento === 'Lima'
    )).toBeTrue();
  });

  it('debe cambiar el estado de un envío', () => {
    component.cambiarEstado(component.envios[0], 'Entregado');

    expect(component.envios[0].estado).toBe('Entregado');
  });

  it('debe rechazar estados inválidos', () => {
    spyOn(window, 'alert');

    component.cambiarEstado(component.envios[0], 'Desconocido');

    expect(component.envios[0].estado).toBe('En tránsito');
    expect(window.alert).toHaveBeenCalled();
  });

  it('debe eliminar lógicamente un envío', () => {
    spyOn(window, 'confirm').and.returnValue(true);

    component.eliminarEnvio(component.envios[0]);

    expect(component.envios[0].activo).toBeFalse();
    expect(component.totalActivos).toBe(9);
  });

  it('debe restaurar un envío eliminado', () => {
    spyOn(window, 'confirm').and.returnValue(true);

    const envio = component.envios[0];

    component.eliminarEnvio(envio);
    component.restaurarEnvio(envio);

    expect(envio.activo).toBeTrue();
  });

  it('debe limpiar los filtros', () => {
    component.busqueda = 'prueba';
    component.filtroEstado = 'Entregado';
    component.filtroDepartamento = 'Lima';

    component.limpiarFiltros();

    expect(component.busqueda).toBe('');
    expect(component.filtroEstado).toBe('');
    expect(component.filtroDepartamento).toBe('');
  });

  it('debe guardar los cambios en localStorage', () => {
    component.cambiarEstado(component.envios[0], 'Entregado');

    const guardados = JSON.parse(
      localStorage.getItem('valexpress_envios') || '[]'
    );

    expect(guardados[0].estado).toBe('Entregado');
  });

  it('debe mostrar las filas de envíos', () => {
    const elemento: HTMLElement = fixture.nativeElement;

    expect(elemento.querySelectorAll('tbody tr').length).toBe(10);
  });

});
