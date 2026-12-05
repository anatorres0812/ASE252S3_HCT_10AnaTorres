
import { Component, EventEmitter, Output } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';

export interface FiltrosEnvios {
  codigo: string;
  destinatario: string;
  tipoDocumento: string;
  documento: string;
  departamento: string;
  provincia: string;
  distrito: string;
  estado: string;
  fechaDesde: string;
  fechaHasta: string;
}

@Component({
  selector: 'app-filtros-envios',
  standalone: true,
  imports: [CommonModule, FormsModule],
  templateUrl: './filtros-envios.html',
  styleUrl: './filtros-envios.css'
})
export class FiltrosEnviosComponent {

  @Output() filtrar = new EventEmitter<FiltrosEnvios>();
  @Output() limpiar = new EventEmitter<void>();

  error = '';
  mensaje = '';

  filtros: FiltrosEnvios = this.inicializarFiltros();

  private inicializarFiltros(): FiltrosEnvios {
    return {
      codigo: '',
      destinatario: '',
      tipoDocumento: '',
      documento: '',
      departamento: '',
      provincia: '',
      distrito: '',
      estado: '',
      fechaDesde: '',
      fechaHasta: ''
    };
  }

  get documentoMaximo(): number {
    return this.filtros.tipoDocumento === 'DNI' ? 8 : 11;
  }

  cambiarDocumento(): void {
    this.filtros.documento = '';
    this.error = '';
  }

  validar(): boolean {
    this.error = '';
    this.mensaje = '';

    const f = this.filtros;
    const documento = f.documento.trim();

    if (f.codigo.length > 30) {
      this.error = 'El código no puede superar 30 caracteres.';
      return false;
    }

    if (f.destinatario.length > 100) {
      this.error = 'El destinatario no puede superar 100 caracteres.';
      return false;
    }

    if (documento && !f.tipoDocumento) {
      this.error = 'Selecciona el tipo de documento.';
      return false;
    }

    if (documento) {
      const longitud = f.tipoDocumento === 'DNI' ? 8 : 11;

      if (!/^\d+$/.test(documento) || documento.length !== longitud) {
        this.error = `El ${f.tipoDocumento} debe contener exactamente ${longitud} números.`;
        return false;
      }
    }

    if (f.provincia && !f.departamento) {
      this.error = 'Selecciona primero el departamento.';
      return false;
    }

    if (f.distrito && !f.provincia) {
      this.error = 'Selecciona primero la provincia.';
      return false;
    }

    if (f.fechaDesde && f.fechaHasta && f.fechaDesde > f.fechaHasta) {
      this.error = 'La fecha inicial no puede ser mayor que la fecha final.';
      return false;
    }

    return true;
  }

  aplicarFiltros(): void {
    if (!this.validar()) return;

    this.filtrar.emit({
      ...this.filtros,
      codigo: this.filtros.codigo.trim(),
      destinatario: this.filtros.destinatario.trim(),
      documento: this.filtros.documento.trim()
    });

    this.mensaje = 'Filtros aplicados correctamente.';
  }

  limpiarFiltros(): void {
    this.filtros = this.inicializarFiltros();
    this.error = '';
    this.mensaje = '';
    this.limpiar.emit();
  }
}
