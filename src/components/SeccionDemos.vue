<template>
<section class="juegos-section seccion" id="seccion-demos">
  <div class="container-modern">

    <div class="section-header">
      <p class="section-eyebrow">Demos y Experiencia</p>
      <h2 class="section-title">Probá nuestras <em>demos</em> y proyectos</h2>
      <p class="section-subtitle">Proyectos jugables que podés probar directamente en el navegador, y trabajos reales que hemos desarrollado.</p>
    </div>

    <div class="juegos-grid">
      <article v-for="item in items" :key="item.id" class="juego-card">
        <a :href="item.url" class="juego-imagen" tabindex="-1" aria-hidden="true">
          <img v-if="item.imagen" :src="item.imagen" alt="" width="1920" height="919" loading="lazy">
        </a>
        <div class="juego-cuerpo">
          <h3 class="juego-nombre">{{ item.nombre }}</h3>
          <p class="juego-resumen">{{ item.resumen }}</p>
          <a :href="item.url" class="juego-enlace" :aria-label="`${item.accion} ${item.nombre}`">
            {{ item.accion }} <span aria-hidden="true">→</span>
          </a>
        </div>
      </article>
    </div>

  </div>
</section>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { sgiUrl } from '../config/sgi.js'
// Misma imagen que usa el juego en su metaetiqueta og:image.
import imgVendedores from '../../juegos_virales/vendedores-capital/assets/og/og-vendedores-capital.png'

// Juego viral: siempre se muestra (no depende del SGI).
const juegos = [
  {
    id: 'vendedores-capital',
    nombre: 'Vendedores Capital 2D',
    resumen: 'Minijuego de vista cenital: vendé tu mercadería por las calles de Buenos Aires sin que te detengan. Una parodia para sensibilizar sobre la realidad de la venta callejera.',
    url: '/juegos_virales/vendedores-capital/',
    imagen: imgVendedores,
    accion: 'Jugar',
  },
]

// Proyectos publicados desde SGI (/api/public/proyectos). Si la API no responde,
// la grilla muestra solo el juego.
const URL_PROYECTOS_API = sgiUrl('/api/public/proyectos')
const items = ref([...juegos])

// Miniatura de al menos 640px de ancho; si no hay, la más grande disponible.
function imagenDe(proyecto) {
  const mini = [...(proyecto.imagen_miniaturas || [])].sort((a, b) => a.w - b.w)
  return mini.find((m) => m.w >= 640)?.url || mini[mini.length - 1]?.url || proyecto.imagen_url || null
}

function desdeApi(proyecto) {
  return {
    id: `sgi-${proyecto.slug}`,
    nombre: proyecto.nombre,
    resumen: proyecto.descripcion_publica || '',
    url: proyecto.url_sitio || '#seccion-contacto',
    imagen: imagenDe(proyecto),
    accion: 'Visitar',
  }
}

onMounted(async () => {
  if (!URL_PROYECTOS_API) return
  try {
    const res = await fetch(URL_PROYECTOS_API)
    if (!res.ok) return
    const json = await res.json()
    if (!json.status || !Array.isArray(json.data)) return
    items.value = [...juegos, ...json.data.map(desdeApi)]
  } catch (err) {
    // Sin red o API caída: se mantiene solo el juego. El error se registra igualmente.
    console.log('[SeccionDemos] No se pudieron cargar los proyectos del SGI:', err)
  }
})
</script>

<style scoped>
.juegos-grid {
  display: grid;
  grid-template-columns: repeat(1, minmax(0, 1fr));
  gap: var(--sp-4);
}

/* 1 columna en móvil, 2 en tablet, 3 en escritorio según el ancho. */
@media (min-width: 640px) {
  .juegos-grid { grid-template-columns: repeat(2, minmax(0, 1fr)); }
}

@media (min-width: 960px) {
  .juegos-grid { grid-template-columns: repeat(3, minmax(0, 1fr)); }
}

.juego-card {
  display: flex;
  flex-direction: column;
  overflow: hidden;
  border: 1px solid var(--border-light);
  border-radius: var(--r-md);
  background: linear-gradient(160deg, var(--surface-raised-strong) 0%, var(--surface-raised) 100%);
  box-shadow: var(--shadow-card);
  transition:
    transform var(--transition-medium),
    border-color var(--transition-medium),
    box-shadow var(--transition-medium);
}

.juego-card:hover {
  transform: translateY(-4px);
  border-color: var(--border-green);
  box-shadow: var(--shadow-hover), var(--ring-green);
}

.juego-imagen { display: block; }

.juego-imagen img {
  display: block;
  width: 100%;
  height: auto;
}

.juego-cuerpo {
  display: flex;
  flex: 1;
  flex-direction: column;
  padding: 1.5rem;
}

.juego-nombre {
  margin-bottom: var(--sp-2);
  color: var(--text-light);
  font-size: var(--fs-h3);
  font-weight: 700;
  line-height: 1.2;
}

.juego-resumen {
  flex: 1;
  white-space: pre-line;
  color: var(--text-gray);
  font-size: var(--fs-sm);
  line-height: 1.65;
}

.juego-enlace {
  align-self: flex-start;
  margin-top: var(--sp-3);
  padding: 0.6rem 1.4rem;
  border: 1px solid var(--primary-green);
  border-radius: var(--r-pill);
  background: rgba(0, 212, 170, 0.12);
  color: var(--primary-green);
  font-size: var(--fs-sm);
  font-weight: 600;
  text-decoration: none;
}

.juego-enlace:hover { background: rgba(0, 212, 170, 0.24); }
</style>
