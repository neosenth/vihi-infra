#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"

IMAGE_REPO="${IMAGE_REPO:-codesark/postgresql-hybrid-17}"
LATEST_TAG="${LATEST_TAG:-latest}"
PLATFORMS="${PLATFORMS:-linux/amd64,linux/arm64}"

if ! command -v docker >/dev/null 2>&1; then
  echo "docker is required but not installed." >&2
  exit 1
fi

if ! docker buildx version >/dev/null 2>&1; then
  echo "docker buildx is required for cross-platform build." >&2
  exit 1
fi

if git -C "$REPO_ROOT" rev-parse --short HEAD >/dev/null 2>&1; then
  GIT_SHA="$(git -C "$REPO_ROOT" rev-parse --short HEAD)"
else
  GIT_SHA="nogit"
fi

VERSION_TAG="${1:-$(date -u +%Y%m%d-%H%M%S)-${GIT_SHA}}"

LATEST_IMAGE="${IMAGE_REPO}:${LATEST_TAG}"
VERSIONED_IMAGE="${IMAGE_REPO}:${VERSION_TAG}"

echo "Building images:"
echo "  - $LATEST_IMAGE"
echo "  - $VERSIONED_IMAGE"
echo "Target platforms: $PLATFORMS"

docker buildx build \
  --platform "$PLATFORMS" \
  -t "$LATEST_IMAGE" \
  -t "$VERSIONED_IMAGE" \
  --push \
  "$SCRIPT_DIR"

echo "Done."
echo "Published tags:"
echo "  - $LATEST_IMAGE"
echo "  - $VERSIONED_IMAGE"
