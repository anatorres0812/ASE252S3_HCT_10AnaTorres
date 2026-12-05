
import { Component, OnInit, inject } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { HttpClient } from '@angular/common/http';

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

interface Envio {
  id: number;
  codigo: string;
  remitente: string;
  destinatario: string;
  documento: string;
  telefono: string;
  peso: number;
  tipoServicio: string;
  departamento: string;
  provincia: string;
  distrito: string;
  direccion: string;
  estado: string;
  fecha: string;
  activo: boolean;
}

@Component({
  selector: 'app-tabla-envios',
  standalone: true,
  imports: [CommonModule, FormsModule],
  templateUrl: './tabla-envios.html',
  styleUrl: './tabla-envios.css'
})
export class TablaEnviosComponent implements OnInit {

  private http = inject(HttpClient);

  private readonly API_URL = 'http://localhost:8080/api/envios';

  envios: Envio[] = [];

  busqueda = '';
  filtroEstado = '';
  filtroDepartamento = '';
  mostrarInactivos = false;

  cargando = false;
  error = '';

  envioSeleccionado: Envio | null = null;
  mostrarDetalle = false;

  ngOnInit(): void {
    this.cargarEnvios();
  }

  // ==========================================
  // CARGAR ENVÍOS DESDE SPRING BOOT / SQL SERVER
  // ==========================================

  cargarEnvios(): void {

    this.cargando = true;
    this.error = '';

    this.http.get<EnvioBackend[]>(this.API_URL)
      .subscribe({
        next: (respuesta) => {

          this.envios = respuesta.map(e => this.convertirEnvio(e));

          this.cargando = false;

          console.log('Envíos cargados desde SQL Server:', this.envios);
        },

        error: (err) => {

          console.error('Error al consultar los envíos:', err);

          this.error = err.status === 0
            ? 'No se pudo conectar con el backend. Verifica que Spring Boot esté iniciado.'
            : `No se pudieron cargar los envíos. Error ${err.status}.`;

          this.cargando = false;
        }
      });
  }

  // ==========================================
  // CONVERTIR RESPUESTA DEL BACKEND A ANGULAR
  // ==========================================

  private convertirEnvio(e: EnvioBackend): Envio {

    return {
      id: e.id,
      codigo: e.codigoSeguimiento,
      remitente: e.remitente,
      destinatario: e.destinatario,
      documento: e.documentoDestinatario,
      telefono: e.telefonoContacto,
      peso: Number(e.pesoKg),
      tipoServicio: this.formatearServicio(e.tipoServicio),
      departamento: e.departamento,
      provincia: e.provincia,
      distrito: e.distrito,
      direccion: e.direccionEntrega,
      estado: this.formatearEstado(e.estadoEnvio),
      fecha: e.fechaRegistro,
      activo: e.estadoRegistro === 'ACTIVO'
    };
  }

  private formatearServicio(servicio: string): string {

    const valor = servicio?.toUpperCase();

    const servicios: Record<string, string> = {
      EXPRESS: 'Express',
      ESTANDAR: 'Estándar',
      ESTÁNDAR: 'Estándar',
      PRIORITARIO: 'Prioritario'
    };

    return servicios[valor] || servicio;
  }

  private formatearEstado(estado: string): string {

    const valor = estado?.toUpperCase();

    const estados: Record<string, string> = {
      PENDIENTE: 'Pendiente',
      EN_TRANSITO: 'En tránsito',
      'EN TRÁNSITO': 'En tránsito',
      ENTREGADO: 'Entregado',
      CANCELADO: 'Cancelado'
    };

    return estados[valor] || estado;
  }

  private estadoParaBackend(estado: string): string {

    const estados: Record<string, string> = {
      'Pendiente': 'PENDIENTE',
      'En tránsito': 'EN_TRANSITO',
      'Entregado': 'ENTREGADO',
      'Cancelado': 'CANCELADO'
    };

    return estados[estado] || estado.toUpperCase();
  }

  private servicioParaBackend(servicio: string): string {

    const servicios: Record<string, string> = {
      'Express': 'EXPRESS',
      'Estándar': 'ESTANDAR',
      'Prioritario': 'PRIORITARIO'
    };

    return servicios[servicio] || servicio.toUpperCase();
  }

  // ==========================================
  // FILTRAR ENVÍOS
  // ==========================================

  get enviosFiltrados(): Envio[] {

    const termino = this.busqueda.trim().toLowerCase();

    return this.envios

      .filter(e => e.activo !== this.mostrarInactivos)

      .filter(e => {

        const coincideBusqueda =
          !termino ||
          e.codigo.toLowerCase().includes(termino) ||
          e.destinatario.toLowerCase().includes(termino) ||
          e.remitente.toLowerCase().includes(termino) ||
          e.documento.includes(termino);

        const coincideEstado =
          !this.filtroEstado ||
          e.estado === this.filtroEstado;

        const coincideDepartamento =
          !this.filtroDepartamento ||
          e.departamento === this.filtroDepartamento;

        return coincideBusqueda &&
          coincideEstado &&
          coincideDepartamento;
      })

      .sort((a, b) =>
        new Date(b.fecha).getTime() -
        new Date(a.fecha).getTime()
      );
  }

  get totalActivos(): number {
    return this.envios.filter(e => e.activo).length;
  }

  get totalInactivos(): number {
    return this.envios.filter(e => !e.activo).length;
  }

  get totalEntregados(): number {
    return this.envios.filter(
      e => e.activo && e.estado === 'Entregado'
    ).length;
  }

  get totalTransito(): number {
    return this.envios.filter(
      e => e.activo && e.estado === 'En tránsito'
    ).length;
  }

  get departamentos(): string[] {
    return [
      ...new Set(this.envios.map(e => e.departamento))
    ].sort();
  }

  // ==========================================
  // VER DETALLE
  // ==========================================

  verDetalle(envio: Envio): void {
    this.envioSeleccionado = envio;
    this.mostrarDetalle = true;
  }

  cerrarDetalle(): void {
    this.mostrarDetalle = false;
    this.envioSeleccionado = null;
  }

  // ==========================================
  // ACTUALIZAR ESTADO EN SQL SERVER
  // ==========================================

  cambiarEstado(envio: Envio, estado: string): void {

    const estados = [
      'Pendiente',
      'En tránsito',
      'Entregado',
      'Cancelado'
    ];

    if (!estados.includes(estado)) {
      alert('Estado de envío no válido.');
      return;
    }

    const datosBackend = {
      remitente: envio.remitente,
      destinatario: envio.destinatario,
      documentoDestinatario: envio.documento,
      telefonoContacto: envio.telefono,
      pesoKg: envio.peso,
      tipoServicio: this.servicioParaBackend(envio.tipoServicio),
      departamento: envio.departamento,
      provincia: envio.provincia,
      distrito: envio.distrito,
      direccionEntrega: envio.direccion,
      estadoEnvio: this.estadoParaBackend(estado)
    };

    this.http.put<EnvioBackend>(
      `${this.API_URL}/${envio.id}`,
      datosBackend
    ).subscribe({

      next: (respuesta) => {

        const actualizado = this.convertirEnvio(respuesta);

        const indice = this.envios.findIndex(
          e => e.id === actualizado.id
        );

        if (indice !== -1) {
          this.envios[indice] = actualizado;
        }

        alert('Estado actualizado correctamente.');
      },

      error: (err) => {

        console.error('Error al actualizar estado:', err);

        alert(
          err.error?.message ||
          'No se pudo actualizar el estado del envío.'
        );

        this.cargarEnvios();
      }
    });
  }

  // ==========================================
  // ELIMINAR LÓGICAMENTE EN SQL SERVER
  // ==========================================

  eliminarEnvio(envio: Envio): void {

    if (!envio.activo) return;

    const confirmar = confirm(
      `¿Deseas eliminar el envío ${envio.codigo}?`
    );

    if (!confirmar) return;

    this.http.delete(
      `${this.API_URL}/${envio.id}`
    ).subscribe({

      next: () => {

        alert('Envío eliminado correctamente.');

        this.cargarEnvios();

        if (this.envioSeleccionado?.id === envio.id) {
          this.cerrarDetalle();
        }
      },

      error: (err) => {

        console.error('Error al eliminar:', err);

        alert(
          err.error?.message ||
          'No se pudo eliminar el envío.'
        );
      }
    });
  }

  // ==========================================
  // RESTAURAR ENVÍO EN SQL SERVER
  // ==========================================

  restaurarEnvio(envio: Envio): void {

    if (envio.activo) return;

    this.http.patch<EnvioBackend>(
      `${this.API_URL}/${envio.id}/restaurar`,
      {}
    ).subscribe({

      next: () => {

        alert('Envío restaurado correctamente.');

        this.cargarEnvios();
      },

      error: (err) => {

        console.error('Error al restaurar:', err);

        alert(
          err.error?.message ||
          'No se pudo restaurar el envío.'
        );
      }
    });
  }

  // ==========================================
  // FILTROS
  // ==========================================

  limpiarFiltros(): void {
    this.busqueda = '';
    this.filtroEstado = '';
    this.filtroDepartamento = '';
  }

  cambiarVista(inactivos: boolean): void {
    this.mostrarInactivos = inactivos;
    this.limpiarFiltros();
  }

  // ==========================================
  // EXPORTAR CSV
  // ==========================================

  exportarCSV(): void {

    const encabezados = [
      'Código',
      'Remitente',
      'Destinatario',
      'Documento',
      'Teléfono',
      'Peso',
      'Servicio',
      'Departamento',
      'Provincia',
      'Distrito',
      'Dirección',
      'Estado',
      'Fecha'
    ];

    const filas = this.enviosFiltrados.map(e => [
      e.codigo,
      e.remitente,
      e.destinatario,
      e.documento,
      e.telefono,
      e.peso,
      e.tipoServicio,
      e.departamento,
      e.provincia,
      e.distrito,
      e.direccion,
      e.estado,
      e.fecha
    ]);

    const contenido = [encabezados, ...filas]
      .map(fila => fila.map(valor =>
        `"${String(valor).replace(/"/g, '""')}"`
      ).join(';'))
      .join('\n');

    const blob = new Blob(
      ['\uFEFF' + contenido],
      { type: 'text/csv;charset=utf-8;' }
    );

    const url = URL.createObjectURL(blob);
    const enlace = document.createElement('a');

    enlace.href = url;
    enlace.download = 'ValExpress-envios.csv';
    enlace.click();

    URL.revokeObjectURL(url);
  }

  // ==========================================
  // PROTEGER TEXTO HTML
  // ==========================================

  private escaparHTML(valor: unknown): string {

    return String(valor ?? '').replace(/[&<>"']/g, caracter => {

      const entidades: { [key: string]: string } = {
        '&': '&amp;',
        '<': '&lt;',
        '>': '&gt;',
        '"': '&quot;',
        "'": '&#39;'
      };

      return entidades[caracter];
    });
  }

  // ==========================================
  // EXPORTAR PDF
  // ==========================================

  exportarPDF(): void {

    const datos = this.enviosFiltrados;

    if (datos.length === 0) {
      alert('No hay envíos para exportar.');
      return;
    }

    const ventana = window.open('', '_blank');

    if (!ventana) {
      alert(
        'El navegador bloqueó la ventana. Permite las ventanas emergentes e inténtalo nuevamente.'
      );
      return;
    }

    const fechaActual = new Date().toLocaleString('es-PE');

    const entregados = datos.filter(
      e => e.estado === 'Entregado'
    ).length;

    const transito = datos.filter(
      e => e.estado === 'En tránsito'
    ).length;

    const pendientes = datos.filter(
      e => e.estado === 'Pendiente'
    ).length;

    const cancelados = datos.filter(
      e => e.estado === 'Cancelado'
    ).length;

    const filas = datos.map(envio => `
      <tr>
        <td>${this.escaparHTML(envio.codigo)}</td>
        <td>${this.escaparHTML(envio.remitente)}</td>
        <td>${this.escaparHTML(envio.destinatario)}</td>
        <td>${this.escaparHTML(envio.documento)}</td>
        <td>${this.escaparHTML(envio.departamento)}</td>
        <td>${this.escaparHTML(envio.provincia)} / ${this.escaparHTML(envio.distrito)}</td>
        <td>${this.escaparHTML(envio.tipoServicio)}</td>
        <td>${this.escaparHTML(envio.estado)}</td>
        <td>${this.escaparHTML(new Date(envio.fecha).toLocaleDateString('es-PE'))}</td>
      </tr>
    `).join('');

    const html = `
      <!DOCTYPE html>
      <html lang="es">
      <head>
        <meta charset="UTF-8">
        <title>Reporte de envíos - ValExpress</title>

        <style>
          * {
            box-sizing: border-box;
          }

          body {
            font-family: Arial, sans-serif;
            color: #153d59;
            margin: 30px;
          }

          .encabezado {
            display: flex;
            justify-content: space-between;
            align-items: center;
            border-bottom: 3px solid #087eae;
            padding-bottom: 18px;
          }

          .marca {
            color: #087eae;
            font-size: 26px;
            font-weight: 900;
            letter-spacing: 2px;
          }

          .subtitulo {
            color: #78909f;
            font-size: 11px;
            margin-top: 6px;
          }

          .fecha {
            color: #78909f;
            font-size: 11px;
            text-align: right;
          }

          h1 {
            font-size: 23px;
            margin: 25px 0 5px;
          }

          .descripcion {
            color: #78909f;
            font-size: 12px;
            margin-bottom: 22px;
          }

          .resumen {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 10px;
            margin-bottom: 25px;
          }

          .resumen-card {
            padding: 14px;
            background: #f1f8fb;
            border: 1px solid #dfedf3;
            border-radius: 8px;
          }

          .resumen-card span {
            display: block;
            color: #78909f;
            font-size: 10px;
            margin-bottom: 7px;
          }

          .resumen-card strong {
            font-size: 21px;
            color: #087eae;
          }

          h2 {
            font-size: 15px;
            margin: 20px 0 12px;
          }

          table {
            width: 100%;
            border-collapse: collapse;
            font-size: 9px;
          }

          thead {
            display: table-header-group;
          }

          th {
            padding: 10px 6px;
            background: #087eae;
            color: white;
            text-align: left;
          }

          td {
            padding: 9px 6px;
            border-bottom: 1px solid #e5edf1;
            overflow-wrap: anywhere;
          }

          tr {
            page-break-inside: avoid;
          }

          tbody tr:nth-child(even) {
            background: #f5f9fb;
          }

          .pie {
            margin-top: 25px;
            padding-top: 12px;
            border-top: 1px solid #dce8ef;
            color: #8295a2;
            font-size: 10px;
            text-align: center;
          }

          @page {
            size: landscape;
            margin: 12mm;
          }

          @media print {
            body {
              margin: 0;
            }

            .no-print {
              display: none;
            }
          }
        </style>
      </head>

      <body>

        <header class="encabezado">
          <div>
            <div class="marca">VALEXPRESS</div>
            <div class="subtitulo">
              SISTEMA DE GESTIÓN DE ENVÍOS Y PAQUETERÍA
            </div>
          </div>

          <div class="fecha">
            <strong>REPORTE DE ENVÍOS</strong><br>
            Generado: ${this.escaparHTML(fechaActual)}
          </div>
        </header>

        <h1>Reporte general de paquetes</h1>

        <p class="descripcion">
          Listado de envíos según los filtros seleccionados en el panel de control.
        </p>

        <div class="resumen">

          <div class="resumen-card">
            <span>Total en reporte</span>
            <strong>${datos.length}</strong>
          </div>

          <div class="resumen-card">
            <span>Entregados</span>
            <strong>${entregados}</strong>
          </div>

          <div class="resumen-card">
            <span>En tránsito</span>
            <strong>${transito}</strong>
          </div>

          <div class="resumen-card">
            <span>Pendientes</span>
            <strong>${pendientes}</strong>
          </div>

        </div>

        <h2>Detalle de paquetes</h2>

        <table>
          <thead>
            <tr>
              <th>CÓDIGO</th>
              <th>REMITENTE</th>
              <th>DESTINATARIO</th>
              <th>DOCUMENTO</th>
              <th>DEPARTAMENTO</th>
              <th>UBICACIÓN</th>
              <th>SERVICIO</th>
              <th>ESTADO</th>
              <th>FECHA</th>
            </tr>
          </thead>

          <tbody>
            ${filas}
          </tbody>
        </table>

        <div class="pie">
          VALEXPRESS - Reporte generado automáticamente |
          Cancelados: ${cancelados} |
          Total de registros: ${datos.length}
        </div>

      </body>
      </html>
    `;

    ventana.document.open();
    ventana.document.write(html);
    ventana.document.close();

    ventana.onload = () => {
      ventana.focus();
      ventana.print();
    };
  }
}
