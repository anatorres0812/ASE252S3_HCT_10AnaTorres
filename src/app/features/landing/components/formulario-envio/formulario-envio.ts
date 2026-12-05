
import { Component, EventEmitter, Output, inject } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { HttpClient } from '@angular/common/http';

export interface Envio {
  id?: number;
  codigo: string;
  remitente: string;
  telefono: string;
  destinatario: string;
  tipoDocumento: string;
  documento: string;
  peso: number;
  tipoServicio: string;
  departamento: string;
  provincia: string;
  distrito: string;
  direccion: string;
  estado: string;
  fechaRegistro: string;
  estadoRegistro: 'ACTIVO' | 'INACTIVO';
}

interface EnvioBackend {
  id: number;
  codigoSeguimiento: string;
  remitente: string;
  destinatario: string;
  documentoDestinatario: string;
  telefonoContacto: string;
  pesoKg: number;
  tipoServicio: string;
  departamento: string;
  provincia: string;
  distrito: string;
  direccionEntrega: string;
  estadoEnvio: string;
  fechaRegistro: string;
  estadoRegistro: 'ACTIVO' | 'INACTIVO';
}

@Component({
  selector: 'app-formulario-envio',
  standalone: true,
  imports: [CommonModule, FormsModule],
  templateUrl: './formulario-envio.html',
  styleUrl: './formulario-envio.css'
})
export class FormularioEnvioComponent {

  private http = inject(HttpClient);

  private readonly API_URL = 'http://localhost:8080/api/envios';

  @Output() envioRegistrado = new EventEmitter<Envio>();

  error = '';
  exito = '';
  mostrarCodigo = '';
  guardando = false;

  envio: Envio = this.nuevoEnvio();

  private nuevoEnvio(): Envio {
    return {
      codigo: '',
      remitente: '',
      telefono: '',
      destinatario: '',
      tipoDocumento: 'DNI',
      documento: '',
      peso: 0,
      tipoServicio: '',
      departamento: '',
      provincia: '',
      distrito: '',
      direccion: '',
      estado: 'PENDIENTE',
      fechaRegistro: '',
      estadoRegistro: 'ACTIVO'
    };
  }

  validar(): boolean {

    this.error = '';
    this.exito = '';

    const e = this.envio;

    if (
      !e.remitente.trim() ||
      !e.telefono.trim() ||
      !e.destinatario.trim() ||
      !e.documento.trim() ||
      !e.tipoServicio ||
      !e.departamento.trim() ||
      !e.provincia.trim() ||
      !e.distrito.trim() ||
      !e.direccion.trim()
    ) {
      this.error = 'Completa todos los campos obligatorios.';
      return false;
    }

    const nombreValido = /^[a-zA-ZáéíóúÁÉÍÓÚñÑüÜ\s'-]{3,100}$/;

    if (!nombreValido.test(e.remitente.trim())) {
      this.error = 'El nombre del remitente no es válido.';
      return false;
    }

    if (!nombreValido.test(e.destinatario.trim())) {
      this.error = 'El nombre del destinatario no es válido.';
      return false;
    }

    if (!/^\d{9}$/.test(e.telefono.trim())) {
      this.error = 'El teléfono debe contener exactamente 9 dígitos.';
      return false;
    }

    const longitud = e.tipoDocumento === 'DNI' ? 8 : 11;

    if (!new RegExp(`^\\d{${longitud}}$`).test(e.documento.trim())) {
      this.error = `El ${e.tipoDocumento} debe contener ${longitud} dígitos.`;
      return false;
    }

    if (
      !Number.isFinite(Number(e.peso)) ||
      Number(e.peso) <= 0 ||
      Number(e.peso) > 100
    ) {
      this.error = 'El peso debe ser mayor que 0 y máximo 100 kg.';
      return false;
    }

    if (e.direccion.trim().length < 5) {
      this.error = 'La dirección debe contener al menos 5 caracteres.';
      return false;
    }

    if (
      e.departamento.trim().length < 2 ||
      e.provincia.trim().length < 2 ||
      e.distrito.trim().length < 2
    ) {
      this.error = 'Verifica los datos de ubicación.';
      return false;
    }

    return true;
  }

  registrarEnvio(): void {

    if (this.guardando || !this.validar()) {
      return;
    }

    this.guardando = true;
    this.error = '';
    this.exito = '';
    this.mostrarCodigo = '';

    // Estructura exacta que espera la entidad Java Envio.
    // El backend genera código, fecha y estados por defecto.
    const datosBackend = {
      remitente: this.envio.remitente.trim(),
      destinatario: this.envio.destinatario.trim(),
      documentoDestinatario: this.envio.documento.trim(),
      telefonoContacto: this.envio.telefono.trim(),
      pesoKg: Number(this.envio.peso),
      tipoServicio: this.envio.tipoServicio,
      departamento: this.envio.departamento.trim(),
      provincia: this.envio.provincia.trim(),
      distrito: this.envio.distrito.trim(),
      direccionEntrega: this.envio.direccion.trim()
    };

    this.http.post<EnvioBackend>(this.API_URL, datosBackend)
      .subscribe({
        next: (respuesta) => {

          const nuevo: Envio = {
            id: respuesta.id,
            codigo: respuesta.codigoSeguimiento,
            remitente: respuesta.remitente,
            telefono: respuesta.telefonoContacto,
            destinatario: respuesta.destinatario,
            tipoDocumento: respuesta.documentoDestinatario.length === 11
              ? 'RUC'
              : 'DNI',
            documento: respuesta.documentoDestinatario,
            peso: Number(respuesta.pesoKg),
            tipoServicio: respuesta.tipoServicio,
            departamento: respuesta.departamento,
            provincia: respuesta.provincia,
            distrito: respuesta.distrito,
            direccion: respuesta.direccionEntrega,
            estado: respuesta.estadoEnvio,
            fechaRegistro: respuesta.fechaRegistro,
            estadoRegistro: respuesta.estadoRegistro
          };

          // Solo se emite cuando Spring Boot confirma el registro.
          this.envioRegistrado.emit(nuevo);

          this.mostrarCodigo = respuesta.codigoSeguimiento;
          this.exito = '¡Envío registrado correctamente!';
          this.error = '';

          this.envio = this.nuevoEnvio();
          this.guardando = false;
        },

        error: (err) => {

          console.error('Error al registrar el envío:', err);

          if (err.status === 0) {
            this.error = 'No se pudo conectar con el servidor. Verifica que Spring Boot esté iniciado.';
          } else if (err.status === 400) {
            this.error = err.error?.message ||
              'Los datos enviados no cumplen las validaciones del backend.';
          } else if (err.status === 409) {
            this.error = 'El código de seguimiento ya existe.';
          } else {
            this.error = err.error?.message ||
              `Error del servidor (${err.status}). No se pudo registrar el envío.`;
          }

          this.guardando = false;
        }
      });
  }

  limpiarFormulario(): void {

    if (this.guardando) {
      return;
    }

    this.envio = this.nuevoEnvio();
    this.error = '';
    this.exito = '';
    this.mostrarCodigo = '';
  }
}
