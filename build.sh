#!/usr/bin/env bash
set -euo pipefail

IMAGE="${IMAGE:-ghcr.io/${GITHUB_REPOSITORY_OWNER:-bighog300}/vtigercrm}"
VERSION="${VERSION:-8.3.0}"
NO_PUSH=false

for arg in "$@"; do
  [ "$arg" = "--no-push" ] && NO_PUSH=true
done

log() {
  echo "[vtiger-build] $*"
}

SCHEMA="schema.sql"
OVERLAY="artifacts/vtiger-installed-overlay.tar.gz"

log "Validating committed Vtiger installation artifacts..."

[ -s "$SCHEMA" ] || {
  log "ERROR: $SCHEMA is missing or empty."
  exit 1
}

[ -s "$OVERLAY" ] || {
  log "ERROR: $OVERLAY is missing or empty."
  exit 1
}

LINES="$(wc -l < "$SCHEMA")"
TABLES="$(grep -c '^CREATE TABLE' "$SCHEMA" || true)"
OVERLAY_FILES="$(tar -tzf "$OVERLAY" | wc -l)"

log "schema.sql: ${LINES} lines, ${TABLES} CREATE TABLE statements"
log "installed filesystem overlay: ${OVERLAY_FILES} files"

[ "$LINES" -ge 100 ] || {
  log "ERROR: schema.sql is unexpectedly small."
  exit 1
}

[ "$TABLES" -ge 100 ] || {
  log "ERROR: schema.sql contains too few tables."
  exit 1
}

tar -tzf "$OVERLAY" | grep -Fx 'modules/Settings/ExtensionStore/models/Extension.php' > /dev/null || {
    log "ERROR: required ExtensionStore model is absent from overlay."
    exit 1
  }

log "Building runtime image ${IMAGE}:${VERSION}..."

docker build   --target runtime   -t "${IMAGE}:${VERSION}"   -t "${IMAGE}:latest"   .

log "Build complete: ${IMAGE}:${VERSION}"

if [ "$NO_PUSH" = true ]; then
  log "Skipping push (--no-push)."
  exit 0
fi

log "Pushing ${IMAGE}:${VERSION} and ${IMAGE}:latest..."
docker push "${IMAGE}:${VERSION}"
docker push "${IMAGE}:latest"

log "Published ${IMAGE}:${VERSION}"
