<template>
<a class="skip-link" href="#seccion-servicios">Saltar al contenido</a>
<SeccionHeader />
<SeccionServicios />
<MetodologiaTrabajo />
<!--
  SECCIÓN PROYECTO PROPIO / profesionales.top OCULTA (temporalmente)
  Se comentó el componente para que no se muestre en la página. El archivo
  components/SeccionProyectoPropio.vue NO fue eliminado.
  Para volver a mostrarla: descomentar esta línea, el import de abajo,
  y la entrada "Proyecto propio" en components/genericos/MenuLateralFlotante.vue.
  <SeccionProyectoPropio />
-->
<!--
  SECCIÓN PORTFOLIO OCULTA (temporalmente)
  Se comentó el componente para que no se muestre en la página. El archivo
  components/SeccionPortfolio.vue NO fue eliminado.
  Para volver a mostrarla: descomentar esta línea, el import de abajo,
  y la entrada "Portfolio" en components/genericos/MenuLateralFlotante.vue
  y el botón "Ver Portfolio" en components/SeccionHeader.vue.
  <SeccionPortfolio />
-->
<SeccionDemos />
<SeccionTecnologias />
<SeccionComponentes />
<SeccionContacto />
<SeccionFooter />
<!--<CustomCursor :config='{ highlighted_tags: [ "a", "button", ".text-res-1", ".circ-met", ".text-effect", ".menu-item" ], 
                            transform_time: ".2s", click_effect_enabled: false }' />-->
<MenuLateralFlotante />
<a
  class="whatsapp-directo"
  href="https://wa.me/5492494243387"
  target="_blank"
  rel="noopener"
  aria-label="Escribinos por WhatsApp"
>
  <svg xmlns="http://www.w3.org/2000/svg" width="28" height="28" viewBox="0 0 24 24" aria-hidden="true">
    <path fill="#FFFFFF" d="M19.05 4.91A9.82 9.82 0 0 0 12.04 2c-5.46 0-9.91 4.45-9.91 9.91c0 1.75.46 3.45 1.32 4.95L2.05 22l5.25-1.38c1.45.79 3.08 1.21 4.74 1.21c5.46 0 9.91-4.45 9.91-9.91c0-2.65-1.03-5.14-2.9-7.01m-7.01 15.24c-1.48 0-2.930-.4-4.2-1.15l-.3-.18l-3.12.82l.83-3.04l-.2-.31a8.26 8.26 0 0 1-1.26-4.38c0-4.54 3.7-8.24 8.24-8.24c2.2 0 4.27.86 5.82 2.42a8.18 8.18 0 0 1 2.41 5.83c.02 4.54-3.68 8.23-8.22 8.23m4.52-6.16c-.25-.12-1.47-.72-1.69-.81c-.23-.08-.39-.12-.56.12c-.17.25-.64.81-.78.97c-.14.17-.29.19-.54.06c-.25-.12-1.05-.39-1.99-1.23c-.74-.66-1.23-1.47-1.38-1.72c-.14-.25-.02-.38.11-.51c.11-.11.25-.29.37-.43s.17-.25.25-.41c.08-.17.04-.31-.02-.43s-.56-1.34-.76-1.84c-.2-.48-.41-.42-.56-.43h-.48c-.17 0-.43.06-.66.31c-.22.25-.86.85-.86 2.07s.89 2.4 1.01 2.56c.12.17 1.75 2.67 4.23 3.74c.59.26 1.05.41 1.41.52c.59.19 1.13.16 1.56.1c.48-.07 1.47-.6 1.67-1.18c.21-.58.21-1.07.14-1.18s-.22-.16-.47-.28"/>
  </svg>
</a>
</template>

<script setup>

import SeccionHeader from './components/SeccionHeader.vue'
import SeccionDemos from './components/SeccionDemos.vue'
import SeccionTecnologias from './components/SeccionTecnologias.vue'
import SeccionComponentes from './components/SeccionComponentes.vue'
// Oculto temporalmente (ver comentario en el template):
// import SeccionPortfolio from './components/SeccionPortfolio.vue'
import SeccionContacto from './components/SeccionContacto.vue'
import SeccionFooter from './components/SeccionFooter.vue'
import SeccionServicios from './components/SeccionServicios.vue'
import MetodologiaTrabajo from './components/MetodologiaTrabajo.vue'
// Oculto temporalmente (ver comentario en el template):
// import SeccionProyectoPropio from './components/SeccionProyectoPropio.vue'
import MenuLateralFlotante from './components/genericos/MenuLateralFlotante.vue'
</script>


<style scoped>
.whatsapp-directo {
  position: fixed;
  right: 20px;
  bottom: 20px;
  z-index: 1000;
  width: 3.5rem;
  height: 3.5rem;
  border-radius: 50%;
  background-color: #25d366;
  display: flex;
  align-items: center;
  justify-content: center;
  box-shadow: rgba(17, 12, 46, 0.15) 0px 48px 100px 0px;
  cursor: pointer;
}
</style>
