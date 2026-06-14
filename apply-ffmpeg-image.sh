#!/bin/bash
# Riapplica l'immagine Nextcloud custom con ffmpeg+ghostscript+HSTS dopo un update.
# Idempotente: rileva la versione corrente, builda local/nextcloud:<ver>-ffmpeg,
# aggiorna il compose CasaOS, ricrea il container, verifica ffmpeg e preview providers.
# Uso: apply-ffmpeg-image.sh [NC_VERSION]   (se omesso, rileva da occ status)
set -e

APP_DIR="/DATA/.casaos/apps/nextcloud"
BUILD_DIR="$APP_DIR/build"
COMPOSE="$APP_DIR/docker-compose.yml"

log() { echo "[$(date '+%H:%M:%S')] $*"; }

# 1. Versione: argomento o rilevata dal container
NC_VERSION="$1"
if [ -z "$NC_VERSION" ]; then
    NC_VERSION=$(docker exec -u www-data nextcloud php occ status 2>/dev/null | grep versionstring | grep -oE '[0-9]+\.[0-9]+\.[0-9]+')
fi
[ -z "$NC_VERSION" ] && { echo 'ERRORE: impossibile determinare NC_VERSION'; exit 1; }
log "Versione Nextcloud: $NC_VERSION"

CUSTOM_IMG="local/nextcloud:${NC_VERSION}-ffmpeg"

# 2. Build immagine custom
log "Build $CUSTOM_IMG ..."
cd "$BUILD_DIR"
HOME=/tmp DOCKER_CONFIG=/tmp/.docker docker build --build-arg NC_VERSION="$NC_VERSION" -t "$CUSTOM_IMG" . 2>&1 | tail -3

# 3. Aggiorna immagine nel compose (qualsiasi image: nextcloud)
cp "$COMPOSE" "$COMPOSE.bak-$(date +%Y%m%d-%H%M%S)"
sed -i -E "s|image: (local/)?nextcloud:.*|image: $CUSTOM_IMG|" "$COMPOSE"
log "Compose aggiornato: $(grep 'image:' $COMPOSE | head -1)"

# 4. Ricrea container
log "Recreate container..."
cd "$APP_DIR"
docker compose up -d 2>&1 | tail -3
sleep 8

# 5. Disattiva maintenance se rimasto attivo dall'update
docker exec -u www-data nextcloud php occ maintenance:mode --off 2>&1 | tail -1

# 6. Assicura preview provider video abilitato
docker exec -u www-data nextcloud php occ config:system:get enabledPreviewProviders >/dev/null 2>&1 || true
docker exec -u www-data nextcloud php occ config:system:set enabledPreviewProviders 0 --value='OC\Preview\Movie' 2>&1 | tail -1

# 7. Verifica
log '=== VERIFICA ==='
echo -n 'ffmpeg: '; docker exec nextcloud which ffmpeg 2>&1 || echo MANCANTE
echo -n 'ghostscript: '; docker exec nextcloud which gs 2>&1 || echo MANCANTE
echo -n 'status: '; curl -s --max-time 10 http://localhost:10081/status.php 2>&1
echo ''
log 'FATTO. Per generare anteprime dei video esistenti: docker exec -u www-data nextcloud php occ preview:generate-all'
