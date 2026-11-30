<template>
  <div class="portfolio-section seccion" id="seccion-portfolio">
    <div class="container-modern">
      
      <!-- Header de la sección -->
      <div class="section-header">
        <h2 class="section-title">Nuestro Portfolio</h2>
        <p class="section-subtitle">
          Algunos de los trabajos que hemos realizado.
        </p>
      </div>

      <!-- Grid de proyectos -->
      <div class="portfolio-grid">
        <div 
          v-for="(proyecto, index) in trabajos" 
          :key="proyecto.id"
          class="portfolio-item-wrapper"
          :style="{ animationDelay: `${index * 0.1}s` }"
        >
          <SubSecPortfolio :data="proyecto" />
        </div>
      </div>

      <!-- CTA de portfolio -->
      <div class="portfolio-cta">
        <div class="cta-content">
          <h3>¿Te gusta nuestro trabajo?</h3>
          <p>Hablemos sobre tu próximo proyecto y cómo podemos ayudarte a alcanzar tus objetivos</p>
          <a href="#seccion-contacto" class="btn-modern">
            Iniciar Proyecto
          </a>
        </div>
      </div>

    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import SubSecPortfolio from './SubSecPortfolio.vue';

// Proyectos locales (sin publicación en SGI). Los publicados en SGI se agregan desde la API.
const trabajosLocales = [
  {
    id: 2,
    titulo: "Instancia propia de Redmine",
    descripcion_organizacion: `Gestiono una instancia propia de Redmine para la organización de las tareas del día a día.`,
    url: "https://redmine.greenborn.com.ar/",
    imgs: ["redmine_1.webp", "redmine_2.webp"],
    tecnologias_usadas: ["Redmine", "Nginx", "MariaDB"]
  },
  {
    id: 3,
    titulo: "Web Hosting Wordpress",
    descripcion_organizacion: `Proporciono servicios de hosting de Wordpress, actualización de plugins y temas, backups, etc. 
      por el momento para un cliente de un blog literario denominado Titanes de Cristal.`,
    url: "https://greenborn.com.ar/",
    imgs: ["wp_1.webp", "wp_2.webp"],
    tecnologias_usadas: ["WordPress", "Nginx", "PHP-FPM", "MariaDB"]
  },
  {
    id: 4,
    titulo: "Mapa de Quejas y Reclamos",
    descripcion_organizacion: `Desarrollé un tablero público de reclamos en donde cualquier usuario puede subir una queja geolocandizándola con 
      su ubicación actual o la que proporcione, una breve descripción y hasta tres imágenes.
      <br><br> Uno de sus objetivos es ser una prueba de concepto y base para posibles aplicaciones que requieran la geolocalización.`,
    url: "https://mapa.greenborn.com.ar",
    imgs: ["mapa_1.webp", "mapa_2.webp", "mapa_3.webp"],
    tecnologias_usadas: ["Open Street Map", "Vue", "Express", "NodeJS", "MariaDB", "MariaDB", "Código Abierto"]
  },
  {
    id: 5,
    titulo: "Componente Vue Cursor Custom",
    descripcion_organizacion: `Componente Vue.js para personalizar el cursor del mouse con efectos visuales avanzados.`,
    url: "https://www.npmjs.com/package/@greenborn/vue-custom-cursor",
    imgs: ["vue_mouse_1.webp"],
    tecnologias_usadas: ["Vue.js", "JavaScript", "NPM"]
  },
  {
    id: 6,
    titulo: "Chat Público",
    descripcion_organizacion: `Sistema de chat en tiempo real para comunicación pública con tecnologías modernas.`,
    url: "https://chat.greenborn.com.ar/",
    imgs: ["chat_1.webp"],
    tecnologias_usadas: ["WebSocket", "Node.js", "Vue.js"]
  }
]

// Fuente remota: proyectos publicados en la web desde SGI (sgi-backend, /api/public/proyectos).
// Si la API no responde, solo se muestran los proyectos locales.
const URL_PROYECTOS_API = import.meta.env.VITE_SGI_API_URL
  ? `${import.meta.env.VITE_SGI_API_URL}/api/public/proyectos`
  : null

const trabajos = ref([...trabajosLocales])

// La descripción llega como texto plano: se escapa antes de convertir los saltos de línea.
function descripcionHtml(texto) {
  const escapado = String(texto || '')
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;')
  return escapado.replace(/\r?\n/g, '<br>')
}

function desdeApi(proyecto) {
  const mini = [...(proyecto.imagen_miniaturas || [])].sort((a, b) => a.w - b.w)
  const imagen = mini.find((m) => m.w >= 640)?.url || mini[mini.length - 1]?.url || proyecto.imagen_url
  return {
    id: proyecto.slug,
    titulo: proyecto.nombre,
    descripcion_organizacion: descripcionHtml(proyecto.descripcion_publica),
    url: proyecto.url_sitio || null,
    imgs: imagen ? [imagen] : [],
    tecnologias_usadas: [],
  }
}

onMounted(async () => {
  if (!URL_PROYECTOS_API) return
  try {
    const res = await fetch(URL_PROYECTOS_API)
    if (!res.ok) return
    const json = await res.json()
    if (!json.status || !Array.isArray(json.data)) return
    const remotos = json.data.map(desdeApi)
    trabajos.value = [...trabajosLocales, ...remotos]
  } catch (err) {
    // Sin red o API caída: se mantienen los proyectos locales.
  }
})
</script>

<style scoped>
.portfolio-section {
  background: var(--surface-0);
  position: relative;
}

.portfolio-section::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  height: 1px;
  background: linear-gradient(90deg, transparent 0%, var(--primary-green) 50%, transparent 100%);
}

.portfolio-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(350px, 1fr));
  gap: 2rem;
  margin-bottom: 4rem;
}

.portfolio-item-wrapper {
  animation: fadeInUp 0.8s ease-out both;
}

.portfolio-cta {
  text-align: center;
  padding: 3rem;
  background: var(--bg-gradient-card);
  border-radius: 20px;
  border: 1px solid var(--border-light);
  margin-top: 2rem;
  animation: fadeInUp 0.8s ease-out 0.5s both;
}

.cta-content h3 {
  font-size: clamp(1.5rem, 3vw, 2rem);
  margin-bottom: 1rem;
  color: var(--text-light);
}

.cta-content p {
  font-size: 1.1rem;
  color: var(--text-gray);
  margin-bottom: 2rem;
  max-width: 500px;
  margin-left: auto;
  margin-right: auto;
}

/* Responsive */
@media (max-width: 768px) {
  .portfolio-grid {
    grid-template-columns: 1fr;
    gap: 1.5rem;
  }
  
  .portfolio-cta {
    padding: 2rem 1.5rem;
  }
}

@media (max-width: 480px) {
  .section-header {
    margin-bottom: 3rem;
  }
  
  .portfolio-cta {
    padding: 1.5rem 1rem;
  }
}
</style>