
import { Component } from '@angular/core';
import { CommonModule } from '@angular/common';

import { NavbarComponent } from '../../components/navbar/navbar.component';
import { HeroComponent } from '../../components/hero/hero.component';
import { ProductosComponent } from '../../components/productos/productos.component';
import { NosotrosComponent } from '../../components/nosotros/nosotros.component';
import { ContactoComponent } from '../../components/contacto/contacto.component';
import { FooterComponent } from '../../components/footer/footer.component';
import { PromocionComponent } from '../../components/promocion/promocion';
import { TablaEnviosComponent } from '../../components/tabla-envios/tabla-envios';
import {
  FormularioEnvioComponent,
  Envio
} from '../../components/formulario-envio/formulario-envio';

@Component({
  selector: 'app-inicio',
  standalone: true,
  imports: [
    CommonModule,
    NavbarComponent,
    HeroComponent,
    ProductosComponent,
    NosotrosComponent,
    ContactoComponent,
    FooterComponent,
    PromocionComponent,
    TablaEnviosComponent,
    FormularioEnvioComponent
  ],
  templateUrl: './inicio.component.html',
  styleUrls: ['./inicio.component.css']
})
export class InicioComponent {

  ultimoEnvioRegistrado: Envio | null = null;

  recibirEnvioRegistrado(envio: Envio): void {

    this.ultimoEnvioRegistrado = envio;

    console.log('Envío confirmado por el backend:', envio);

  }

}
