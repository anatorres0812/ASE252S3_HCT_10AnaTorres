
import { Component } from '@angular/core';
import { CommonModule } from '@angular/common';

@Component({
  selector: 'app-nosotros',
  standalone: true,
  imports: [CommonModule],
  templateUrl: './nosotros.component.html',
  styleUrl: './nosotros.component.css'
})
export class NosotrosComponent {

  valores = [
    {
      icono: '🛡️',
      titulo: 'Seguridad',
      descripcion: 'Protegemos cada paquete durante todo su proceso de envío.'
    },
    {
      icono: '⚡',
      titulo: 'Rapidez',
      descripcion: 'Trabajamos para que cada entrega llegue oportunamente.'
    },
    {
      icono: '🤝',
      titulo: 'Confianza',
      descripcion: 'Construimos relaciones transparentes con nuestros clientes.'
    },
    {
      icono: '📦',
      titulo: 'Compromiso',
      descripcion: 'Nos responsabilizamos de cada envío desde el origen hasta su destino.'
    }
  ];

  caracteristicas = [
    'Gestión organizada de envíos.',
    'Seguimiento de paquetes.',
    'Control de estados de entrega.',
    'Atención orientada al cliente.'
  ];

}
