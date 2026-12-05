
import { Component } from '@angular/core';
import { CommonModule } from '@angular/common';

@Component({
  selector: 'app-promocion',
  standalone: true,
  imports: [CommonModule],
  templateUrl: './promocion.html',
  styleUrl: './promocion.css'
})
export class PromocionComponent {

  promociones = [
    {
      numero: '01',
      icono: '📦',
      etiqueta: 'ENVÍOS',
      titulo: 'Prepara tus paquetes',
      descripcion: 'Organiza los datos de tus paquetes y destinatarios para facilitar cada entrega.',
      beneficio: 'Registro organizado'
    },
    {
      numero: '02',
      icono: '⚡',
      etiqueta: 'SERVICIO EXPRESS',
      titulo: 'Elige rapidez',
      descripcion: 'Conoce nuestra alternativa de servicio express para gestionar tus envíos prioritarios.',
      beneficio: 'Atención prioritaria'
    },
    {
      numero: '03',
      icono: '📍',
      etiqueta: 'SEGUIMIENTO',
      titulo: 'Ubica tu envío',
      descripcion: 'Consulta el estado de tus paquetes utilizando tu código de seguimiento.',
      beneficio: 'Información de entrega'
    }
  ];

}
