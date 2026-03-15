#!/bin/bash
# UniApp Flutter runner — auto-detects Cloudflare tunnel URL from Docker logs
# Usage: ./run.sh [flutter run args...]
#   ./run.sh                  → physical device via tunnel
#   ./run.sh --emulator       → Android emulator (10.0.2.2)
#   ./run.sh -d chrome        → Web (localhost)

set -e

# ANSI colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# Check if --emulator flag is passed
USE_EMULATOR=false
ARGS=()
for arg in "$@"; do
  if [ "$arg" = "--emulator" ]; then
    USE_EMULATOR=true
  else
    ARGS+=("$arg")
  fi
done

# Determine API base URL
if [ "$USE_EMULATOR" = true ]; then
  API_URL="http://10.0.2.2:8000/api/v1"
  echo -e "${GREEN}Mode: Android Emulator${NC}"
  echo -e "API:  ${API_URL}"
else
  # Auto-detect Cloudflare tunnel URL from Docker logs
  TUNNEL_URL=$(docker logs univercity-cloudflared-1 2>&1 | grep -oP 'https://[a-z0-9-]+\.trycloudflare\.com' | tail -1)

  if [ -z "$TUNNEL_URL" ]; then
    echo -e "${RED}Cloudflare tunnel URL bulunamadi!${NC}"
    echo -e "${YELLOW}Docker servislerini kontrol edin: docker-compose ps${NC}"
    echo -e "Fallback: localhost kullaniliyor..."
    API_URL="http://localhost:8000/api/v1"
  else
    API_URL="${TUNNEL_URL}/api/v1"
    echo -e "${GREEN}Mode: Physical Device (Cloudflare Tunnel)${NC}"
    echo -e "Tunnel: ${TUNNEL_URL}"
  fi
  echo -e "API:    ${API_URL}"
fi

echo ""

# Vendor log noise filter
NOISE_FILTER="gralloc|BLAST|libMEOW|ApkAssets|ImeTracker|InputMethod|WindowOnBack|config_debug|BufferQueue|OpenGLRenderer|AHardwareBuffer|GraphicBuffer|Choreographer|FBI |libc |libmbrainSDK|ProfileInstaller|TranClass|os\.LiceInfo|ScrollIdentify|TranFling|TranActivity|InsetsController|AssistStructure|hw-ProcessState|mple\.univercity|Compiler allocated|DpiHelper|meow "

flutter run --dart-define=API_BASE_URL="$API_URL" "${ARGS[@]}" 2>&1 | grep -v -E "$NOISE_FILTER"
