import { NgModule } from '@angular/core';
import { TablaEnvios } from './features/landing/components/tabla-envios/tabla-envios';
import { Promocion } from './features/landing/components/promocion/promocion';
import { FormularioEnvio } from './features/landing/components/formulario-envio/formulario-envio';
import { FiltrosEnvios } from './features/landing/components/filtros-envios/filtros-envios';

@NgModule({
  imports: [],
  declarations: [
    TablaEnvios,
    Promocion,
    FormularioEnvio,
    FiltrosEnvios
  ]
})
export class AppModule {}