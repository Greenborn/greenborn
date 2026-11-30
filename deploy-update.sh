#!/usr/bin/env bash
set -euo pipefail

# ──────────────────────────────────────────────
# deploy-update.sh
# Siempre:
#   1. Local: bump de versión en package.json (+0.0.1), commit y push.
#   2. Servidor: git pull de la rama y npm run build en /var/www/greenborn.com.ar.
# Credenciales: deploy/deploy.credentials (ignorado por git).
# ──────────────────────────────────────────────

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CREDS_FILE="$SCRIPT_DIR/deploy/deploy.credentials"
PKG_FILE="$SCRIPT_DIR/package.json"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

info()  { echo -e "${CYAN}[INFO]${NC}  $*"; }
ok()    { echo -e "${GREEN}[OK]${NC}    $*"; }
warn()  { echo -e "${YELLOW}[WARN]${NC}  $*"; }
error() { echo -e "${RED}[ERROR]${NC} $*" >&2; }
die()   { error "$*"; exit 1; }

[[ $# -eq 0 ]] || { [[ "$1" == "-h" || "$1" == "--help" ]] && { sed -n '3,9p' "$0"; exit 0; }; die "Este script no recibe argumentos"; }

# ─── Credenciales ──────────────────────────────
[[ -f "$CREDS_FILE" ]] || die "No existe $CREDS_FILE"
# shellcheck source=/dev/null
source "$CREDS_FILE"
: "${SSH_HOST:?Falta SSH_HOST}"
: "${SSH_PORT:?Falta SSH_PORT}"
: "${SSH_USER:?Falta SSH_USER}"
: "${SSH_PASSWORD:?Falta SSH_PASSWORD}"
: "${REMOTE_PATH:?Falta REMOTE_PATH}"
GIT_BRANCH="${GIT_BRANCH:-master}"

for cmd in node git sshpass ssh; do
  command -v "$cmd" >/dev/null 2>&1 || die "Falta el comando: $cmd"
done

export SSHPASS="$SSH_PASSWORD"
SSH_OPTS=(-p "$SSH_PORT" -o StrictHostKeyChecking=accept-new -o ServerAliveInterval=30)
remote() { sshpass -e ssh "${SSH_OPTS[@]}" "$SSH_USER@$SSH_HOST" "$@"; }

cd "$SCRIPT_DIR"

# ─── 1. Local: bump + commit + push ────────────
CURRENT_BRANCH="$(git rev-parse --abbrev-ref HEAD)"
[[ "$CURRENT_BRANCH" == "$GIT_BRANCH" ]] || die "Estás en '$CURRENT_BRANCH', el deploy requiere '$GIT_BRANCH'"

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
git commit -m "chore: bump versión a $NEW_VERSION" -- package.json >/dev/null
ok "Bump commiteado"

info "Pusheando a origin/$GIT_BRANCH..."
git push origin "$GIT_BRANCH" || die "El push falló; no se despliega"
ok "Push OK"

if [[ -n "$(git status --porcelain --untracked-files=no | grep -v '^ M package.json$' || true)" ]]; then
  warn "Hay cambios locales sin commitear que NO se desplegarán (el server usa lo pusheado):"
  git status --porcelain --untracked-files=no | grep -v '^ M package.json$' | sed 's/^/        /'
fi

# ─── 2. Servidor: pull + build ─────────────────
info "Conectando a $SSH_HOST:$SSH_PORT y desplegando en $REMOTE_PATH..."
remote bash -s -- "$REMOTE_PATH" "$GIT_BRANCH" "$NEW_VERSION" <<'REMOTE_EOF'
set -euo pipefail
REMOTE_PATH="$1"; GIT_BRANCH="$2"; NEW_VERSION="$3"
cd "$REMOTE_PATH"

echo "[remoto] Estado git antes del pull:"
git status -sb | head -20

# Cambios locales en el server (ej. .env) se guardan y se reaplican tras el pull
STASHED=false
if [[ -n "$(git status --porcelain --untracked-files=no)" ]]; then
  echo "[remoto] Cambios locales tracked detectados; se guardan con git stash"
  git stash push -m "deploy-auto $(date +%Y%m%d-%H%M%S)"
  STASHED=true
fi

git fetch origin
git checkout "$GIT_BRANCH"
git pull --ff-only origin "$GIT_BRANCH"
echo "[remoto] HEAD: $(git log --oneline -1)"

if $STASHED; then
  if git stash pop; then
    echo "[remoto] Cambios locales reaplicados"
  else
    echo "[remoto] ATENCIÓN: conflicto al reaplicar el stash; revisar con git status / git stash list" >&2
    exit 1
  fi
fi

echo "[remoto] Instalando dependencias (npm ci, respeta package-lock.json)..."
npm ci --no-audit --no-fund

echo "[remoto] Build..."
npm run build

echo "[remoto] Build OK. Versión desplegada: $NEW_VERSION"
REMOTE_EOF
ok "Pull y build en el servidor OK"

# ─── 3. Healthcheck ────────────────────────────
CODE=$(curl -s -o /dev/null -w '%{http_code}' --max-time 15 "https://greenborn.com.ar/" || echo "000")
if [[ "$CODE" == "200" ]]; then
  ok "greenborn.com.ar responde HTTP 200"
else
  warn "greenborn.com.ar respondió HTTP $CODE (se esperaba 200)"
fi

echo ""
echo -e "${GREEN}══════════════════════════════════════════════${NC}"
echo -e "${GREEN}  DEPLOY COMPLETADO — versión $NEW_VERSION${NC}"
echo -e "${GREEN}══════════════════════════════════════════════${NC}"
