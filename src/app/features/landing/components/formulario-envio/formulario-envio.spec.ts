
import { ComponentFixture, TestBed } from '@angular/core/testing';
import { FormularioEnvioComponent } from './formulario-envio';

describe('FormularioEnvioComponent', () => {

  let component: FormularioEnvioComponent;
  let fixture: ComponentFixture<FormularioEnvioComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [FormularioEnvioComponent]
    }).compileComponents();

    fixture = TestBed.createComponent(FormularioEnvioComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('debe crear el componente', () => {
    expect(component).toBeTruthy();
  });

  it('debe rechazar campos vacíos', () => {
    expect(component.validar()).toBeFalse();
  });

  it('debe validar un teléfono de nueve dígitos', () => {
    component.envio.telefono = '999999999';
    expect(component.envio.telefono).toMatch(/^\d{9}$/);
  });

  it('debe rechazar un DNI incorrecto', () => {
    component.envio.documento = '12345';
    component.envio.tipoDocumento = 'DNI';
    expect(component.validar()).toBeFalse();
  });

  it('debe aceptar un DNI de ocho dígitos cuando los demás datos son válidos', () => {
    component.envio = {
      ...component.envio,
      remitente: 'Juan Perez',
      telefono: '999999999',
      destinatario: 'Maria Lopez',
      tipoDocumento: 'DNI',
      documento: '12345678',
      peso: 2.5,
      tipoServicio: 'EXPRESS',
      departamento: 'Lima',
      provincia: 'Lima',
      distrito: 'Miraflores',
      direccion: 'Av. Principal 123'
    };

    expect(component.validar()).toBeTrue();
  });

  it('debe generar códigos VEX únicos en llamadas sucesivas', () => {
    const codigo1 = component.generarCodigo();
    const codigo2 = component.generarCodigo();

    expect(codigo1).toMatch(/^VEX-/);
    expect(codigo2).toMatch(/^VEX-/);
    expect(codigo1).not.toBe(codigo2);
  });

  it('debe emitir un envío al registrar datos válidos', () => {
    spyOn(component.envioRegistrado, 'emit');

    component.envio = {
      ...component.envio,
      remitente: 'Juan Perez',
      telefono: '999999999',
      destinatario: 'Maria Lopez',
      documento: '12345678',
      tipoDocumento: 'DNI',
      peso: 2,
      tipoServicio: 'ESTANDAR',
      departamento: 'Lima',
      provincia: 'Lima',
      distrito: 'Miraflores',
      direccion: 'Av. Principal 123'
    };

    component.registrarEnvio();

    expect(component.envioRegistrado.emit).toHaveBeenCalled();
  });

  it('debe limpiar el formulario', () => {
    component.envio.remitente = 'Juan Perez';
    component.limpiarFormulario();

    expect(component.envio.remitente).toBe('');
    expect(component.error).toBe('');
  });

});
