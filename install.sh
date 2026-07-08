#!/usr/bin/env bash
set -Eeuo pipefail

ORANGE='\033[38;5;208m'; GREEN='\033[0;32m'; RED='\033[0;31m'; NC='\033[0m'
log(){ echo -e "${ORANGE}[SiteBot]${NC} $*"; }
ok(){ echo -e "${GREEN}✓${NC} $*"; }
fail(){ echo -e "${RED}✗${NC} $*"; exit 1; }

log "SiteBot self-hosted kurulum başlatılıyor..."
command -v docker >/dev/null 2>&1 || fail "Docker bulunamadı. Önce Docker kurun: https://docs.docker.com/engine/install/"
docker compose version >/dev/null 2>&1 || fail "Docker Compose bulunamadı."

RAM_GB=$(awk '/MemTotal/ {printf "%.0f", $2/1024/1024}' /proc/meminfo 2>/dev/null || echo 0)
DISK_GB=$(df -BG . | awk 'NR==2{gsub("G","",$4);print $4}')
ok "RAM: ${RAM_GB} GB"
ok "Boş disk: ${DISK_GB} GB"

if command -v nvidia-smi >/dev/null 2>&1; then
  GPU_INFO=$(nvidia-smi --query-gpu=name,memory.total --format=csv,noheader | head -1 || true)
  ok "GPU algılandı: ${GPU_INFO}"
else
  log "GPU bulunamadı. CPU fallback modeli seçilecek."
fi

mkdir -p sitebot && cd sitebot
if [ ! -f .env ]; then
  cat > .env <<ENV
SITEBOT_ENV=production
DOMAIN=localhost
POSTGRES_PASSWORD=$(openssl rand -hex 24 2>/dev/null || date +%s%N)
JWT_SECRET=$(openssl rand -hex 32 2>/dev/null || date +%s%N)
AI_PROVIDER=mock
SITEBOT_MODEL_PROFILE=auto
ENV
  ok ".env oluşturuldu"
fi

cat > docker-compose.yml <<'YAML'
services:
  api:
    image: ghcr.io/open-sitebot/sitebot-api:latest
    restart: unless-stopped
    env_file: .env
    ports:
      - "8000:8000"
  admin:
    image: ghcr.io/open-sitebot/sitebot-admin:latest
    restart: unless-stopped
    ports:
      - "8080:80"
YAML

log "Demo compose dosyası yazıldı. Gerçek production image yayınlandığında aşağıdaki komut kullanılır:"
echo "docker compose up -d"
log "Admin panel: http://localhost:8080"
log "API: http://localhost:8000"
