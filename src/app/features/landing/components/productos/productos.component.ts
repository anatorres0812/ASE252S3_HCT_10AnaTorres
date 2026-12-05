
import { Component } from '@angular/core';
import { CommonModule } from '@angular/common';

@Component({
  selector: 'app-productos',
  standalone: true,
  imports: [CommonModule],
  templateUrl: './productos.component.html',
  styleUrl: './productos.component.css'
})
export class ProductosComponent {

  servicios = [
    {
      icono: '📦',
      numero: '01',
      titulo: 'Envíos estándar',
      descripcion: 'Transportamos tus paquetes con un servicio organizado y seguro hasta su destino.',
      caracteristica: 'Ideal para envíos regulares',
      tipo: 'ESTANDAR'
    },
    {
      icono: '⚡',
      numero: '02',
      titulo: 'Envíos express',
      descripcion: 'Una alternativa rápida para paquetes que necesitan llegar en menor tiempo.',
      caracteristica: 'Atención prioritaria',
      tipo: 'EXPRESS'
    },
    {
      icono: '🚀',
      numero: '03',
      titulo: 'Envíos prioritarios',
      descripcion: 'Gestionamos tus paquetes con atención preferente durante el proceso de entrega.',
      caracteristica: 'Gestión preferencial',
      tipo: 'PRIORITARIO'
    },
    {
      icono: '📍',
      numero: '04',
      titulo: 'Seguimiento de envíos',
      descripcion: 'Consulta la información y el estado de tus paquetes mediante su código de seguimiento.',
      caracteristica: 'Control de entregas',
      tipo: 'SEGUIMIENTO'
    }
  ];

}
