#!/usr/bin/env bash
set -euo pipefail

# ──────────────────────────────────────────────
# deploy-update.sh
# 1. Sube la versión de package.json (+0.0.1) y la commitea.
# 2. Compila el frontend (npm run build).
# 3. Respalda el dist remoto y sincroniza dist/ en el servidor.
# Credenciales: deploy/deploy.credentials (ignorado por git).
#
# Uso: ./deploy-update.sh [--push] [--no-bump] [--dry-run]
#   --push      hace git push de la rama actual tras el commit del bump
#   --no-bump   no modifica la versión (útil para reintentar un deploy)
#   --dry-run   muestra qué haría el rsync sin transferir nada
# ──────────────────────────────────────────────

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CREDS_FILE="$SCRIPT_DIR/deploy/deploy.credentials"
PKG_FILE="$SCRIPT_DIR/package.json"

# ─── Colores ───────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

info()  { echo -e "${CYAN}[INFO]${NC}  $*"; }
ok()    { echo -e "${GREEN}[OK]${NC}    $*"; }
warn()  { echo -e "${YELLOW}[WARN]${NC}  $*"; }
error() { echo -e "${RED}[ERROR]${NC} $*" >&2; }

# ─── Opciones ──────────────────────────────────
DO_PUSH=false
DO_BUMP=true
DRY_RUN=false
for arg in "$@"; do
  case "$arg" in
    --push)     DO_PUSH=true ;;
    --no-bump)  DO_BUMP=false ;;
    --dry-run)  DRY_RUN=true ;;
    -h|--help)  sed -n '3,14p' "$0"; exit 0 ;;
    *) error "Argumento desconocido: $arg"; exit 1 ;;
  esac
done

# ─── Credenciales ──────────────────────────────
if [[ ! -f "$CREDS_FILE" ]]; then
  error "No existe $CREDS_FILE"
  exit 1
fi
# shellcheck source=/dev/null
source "$CREDS_FILE"
: "${SSH_HOST:?Falta SSH_HOST en deploy.credentials}"
: "${SSH_PORT:?Falta SSH_PORT en deploy.credentials}"
: "${SSH_USER:?Falta SSH_USER en deploy.credentials}"
: "${SSH_PASSWORD:?Falta SSH_PASSWORD en deploy.credentials}"
: "${REMOTE_PATH:?Falta REMOTE_PATH en deploy.credentials}"

REMOTE_DIST="$REMOTE_PATH/dist"
SSH_OPTS=(-p "$SSH_PORT" -o StrictHostKeyChecking=accept-new -o ServerAliveInterval=30)
export SSHPASS="$SSH_PASSWORD"

for cmd in node npm rsync sshpass git; do
  command -v "$cmd" >/dev/null 2>&1 || { error "Falta el comando: $cmd"; exit 1; }
done

remote() { sshpass -e ssh "${SSH_OPTS[@]}" "$SSH_USER@$SSH_HOST" "$@"; }

cd "$SCRIPT_DIR"

# ─── 1. Bump de versión (+0.0.1) ───────────────
if $DO_BUMP; then
  info "Subiendo versión (+0.0.1) en package.json..."
  NEW_VERSION=$(node -e '
    const fs = require("fs");
    const f = process.argv[1];
    const p = JSON.parse(fs.readFileSync(f, "utf8"));
    const v = p.version.split(".");
    v[2] = String(Number(v[2]) + 1);
    p.version = v.join(".");
    fs.writeFileSync(f, JSON.stringify(p, null, 2) + "\n");
    console.log(p.version);
  ' "$PKG_FILE")
  ok "Nueva versión: $NEW_VERSION"

  git add package.json
  if git diff --cached --quiet; then
    warn "package.json no cambió; se omite el commit"
  else
    git commit -m "chore: bump versión a $NEW_VERSION" -- package.json >/dev/null
    ok "Bump commiteado"
    if $DO_PUSH; then
      git push origin "$(git rev-parse --abbrev-ref HEAD)"
      ok "Bump pusheado"
    else
      warn "Bump no pusheado (usa --push para pushear)"
    fi
  fi
else
  NEW_VERSION=$(node -p 'require(process.argv[1]).version' "$PKG_FILE")
  info "Sin bump. Versión actual: $NEW_VERSION"
fi

# ─── 2. Build ──────────────────────────────────
info "Compilando frontend (npm run build)..."
npm run build
[[ -d "$SCRIPT_DIR/dist" ]] || { error "No se generó dist/"; exit 1; }
ok "Build generado en dist/"

# ─── 3. Verificar conexión y ruta remota ───────
info "Verificando conexión SSH a $SSH_HOST:$SSH_PORT..."
remote "test -d '$REMOTE_PATH'" || { error "No existe $REMOTE_PATH en el servidor"; exit 1; }
ok "Conexión OK y ruta encontrada"

# ─── 4. Respaldo del dist remoto ───────────────
TS=$(date +%Y%m%d-%H%M%S)
BACKUP_DIR="$REMOTE_PATH/dist.prev-$TS"
if $DRY_RUN; then
  info "[dry-run] Se respaldaría dist en $BACKUP_DIR"
else
  info "Respaldando dist remoto en $BACKUP_DIR..."
  remote "if [ -d '$REMOTE_DIST' ]; then cp -a '$REMOTE_DIST' '$BACKUP_DIR'; else mkdir -p '$REMOTE_DIST'; fi"
  ok "Respaldo listo"
fi

# ─── 5. Sincronizar dist ───────────────────────
info "Sincronizando dist/ → $REMOTE_DIST ..."
RSYNC_OPTS=(-avz --delete -e "sshpass -e ssh ${SSH_OPTS[*]}")
$DRY_RUN && RSYNC_OPTS+=(--dry-run)
rsync "${RSYNC_OPTS[@]}" "$SCRIPT_DIR/dist/" "$SSH_USER@$SSH_HOST:$REMOTE_DIST/"
$DRY_RUN || ok "dist sincronizado"

# ─── 6. Healthcheck ────────────────────────────
if ! $DRY_RUN; then
  info "Verificando sitio..."
  CODE=$(curl -s -o /dev/null -w '%{http_code}' --max-time 15 "https://greenborn.com.ar/" || echo "000")
  if [[ "$CODE" == "200" ]]; then
    ok "greenborn.com.ar responde HTTP 200"
  else
    warn "greenborn.com.ar respondió HTTP $CODE (se esperaba 200)"
  fi
fi

echo ""
echo -e "${GREEN}══════════════════════════════════════════════${NC}"
echo -e "${GREEN}  DEPLOY COMPLETADO — versión $NEW_VERSION${NC}"
echo -e "${GREEN}══════════════════════════════════════════════${NC}"
echo "  Servidor:  $SSH_HOST:$SSH_PORT"
echo "  Ruta:      $REMOTE_DIST"
echo "  Respaldo:  $BACKUP_DIR"
echo "  Rollback:  ssh ... 'rm -rf $REMOTE_DIST && mv $BACKUP_DIR $REMOTE_DIST'"
