
import { Component } from '@angular/core';
import { CommonModule } from '@angular/common';

@Component({
  selector: 'app-footer',
  standalone: true,
  imports: [CommonModule],
  templateUrl: './footer.component.html',
  styleUrl: './footer.component.css'
})
export class FooterComponent {

  anioActual = new Date().getFullYear();

  enlaces = [
    { nombre: 'Inicio', destino: '#inicio' },
    { nombre: 'Servicios', destino: '#productos' },
    { nombre: 'Nosotros', destino: '#nosotros' },
    { nombre: 'Contacto', destino: '#contacto' }
  ];

  servicios = [
    'Envíos nacionales',
    'Seguimiento de paquetes',
    'Paquetería',
    'Entrega a domicilio'
  ];

  correo = 'atencion@valexpress.com';

  telefono = '+51 999 999 999';

}
