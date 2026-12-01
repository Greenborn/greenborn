// Base URL del backend SGI (VITE_SGI_API_URL en .env). Todas las consultas públicas
// al SGI deben construirse con sgiUrl() para usar siempre la misma base.
const BASE = (import.meta.env.VITE_SGI_API_URL || '').replace(/\/+$/, '')

export const SGI_API_URL = BASE || null

export function sgiUrl(path) {
  return SGI_API_URL ? `${SGI_API_URL}${path}` : null
}
