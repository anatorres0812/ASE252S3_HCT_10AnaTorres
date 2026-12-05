
import { Component } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule, NgForm } from '@angular/forms';

interface Contacto {
  nombre: string;
  correo: string;
  asunto: string;
  mensaje: string;
}

@Component({
  selector: 'app-contacto',
  standalone: true,
  imports: [CommonModule, FormsModule],
  templateUrl: './contacto.component.html',
  styleUrl: './contacto.component.css'
})
export class ContactoComponent {

  contacto: Contacto = {
    nombre: '',
    correo: '',
    asunto: '',
    mensaje: ''
  };

  enviado = false;
  errorGeneral = '';

  patronNombre = /^[a-zA-ZáéíóúÁÉÍÓÚñÑüÜ\s]+$/;
  patronCorreo = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;

  enviarMensaje(formulario: NgForm): void {

    this.enviado = false;
    this.errorGeneral = '';

    if (formulario.invalid) {
      formulario.control.markAllAsTouched();
      this.errorGeneral = 'Revisa los campos marcados antes de continuar.';
      return;
    }

    const nombre = this.contacto.nombre.trim();
    const correo = this.contacto.correo.trim();
    const asunto = this.contacto.asunto.trim();
    const mensaje = this.contacto.mensaje.trim();

    if (
      !nombre ||
      !correo ||
      !asunto ||
      !mensaje
    ) {
      this.errorGeneral = 'Todos los campos son obligatorios.';
      return;
    }

    if (!this.patronNombre.test(nombre)) {
      this.errorGeneral = 'El nombre solamente debe contener letras.';
      return;
    }

    if (!this.patronCorreo.test(correo)) {
      this.errorGeneral = 'Ingresa un correo electrónico válido.';
      return;
    }

    if (mensaje.length < 15) {
      this.errorGeneral = 'El mensaje debe tener al menos 15 caracteres.';
      return;
    }

    const nuevaConsulta = {
      id: Date.now(),
      nombre,
      correo,
      asunto,
      mensaje,
      fecha: new Date().toISOString()
    };

    try {
      const consultas = JSON.parse(
        localStorage.getItem('consultasValExpress') || '[]'
      );

      consultas.push(nuevaConsulta);

      localStorage.setItem(
        'consultasValExpress',
        JSON.stringify(consultas)
      );

      this.enviado = true;

      formulario.resetForm({
        nombre: '',
        correo: '',
        asunto: '',
        mensaje: ''
      });

      this.contacto = {
        nombre: '',
        correo: '',
        asunto: '',
        mensaje: ''
      };

    } catch {
      this.errorGeneral = 'No se pudo guardar la consulta. Inténtalo nuevamente.';
    }
  }
}
