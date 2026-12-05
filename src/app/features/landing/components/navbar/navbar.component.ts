
import { Component } from '@angular/core';
import { CommonModule } from '@angular/common';

@Component({
  selector: 'app-navbar',
  standalone: true,
  imports: [CommonModule],
  templateUrl: './navbar.component.html',
  styleUrl: './navbar.component.css'
})
export class NavbarComponent {

  menuAbierto = false;

  enlaces = [
    { nombre: 'Inicio', ruta: '#inicio' },
    { nombre: 'Servicios', ruta: '#servicios' },
    { nombre: 'Nosotros', ruta: '#nosotros' },
    { nombre: 'Contacto', ruta: '#contacto' }
  ];

  alternarMenu(): void {
    this.menuAbierto = !this.menuAbierto;
  }

  cerrarMenu(): void {
    this.menuAbierto = false;
  }
}
