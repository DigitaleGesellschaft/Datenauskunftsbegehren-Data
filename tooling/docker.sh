#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

CMD="${1:-}"

NODE_IMAGE="node:26"

# Interactive flags only when attached to a terminal (e.g. not in scripts/CI)
TTY_FLAGS=()
if [ -t 0 ] && [ -t 1 ]; then
  TTY_FLAGS=(-it)
fi

# Run as the current user so generated files are not owned by root
USER_FLAGS=(-u "$(id -u):$(id -g)" -e HOME=/tmp)

case "$CMD" in
  yamllint)
    docker run --rm "${TTY_FLAGS[@]}" \
      -v "$PROJECT_ROOT/:/data" \
      cytopia/yamllint \
      -c /data/.github/workflows/yamlconfig /data
    ;;
  build)
    docker run --rm "${TTY_FLAGS[@]}" "${USER_FLAGS[@]}" \
      -v "$PROJECT_ROOT/:/app" \
      -w /app \
      "$NODE_IMAGE" \
      sh -c "npm install && npm run compile"
    ;;
  lint)
    docker run --rm "${TTY_FLAGS[@]}" "${USER_FLAGS[@]}" \
      -v "$PROJECT_ROOT/:/app" \
      -w /app \
      "$NODE_IMAGE" \
      sh -c "npm install && npm run lint"
    ;;
  test)
    docker run --rm "${TTY_FLAGS[@]}" "${USER_FLAGS[@]}" \
      -v "$PROJECT_ROOT/:/app" \
      -w /app \
      "$NODE_IMAGE" \
      sh -c "npm install && npm run lint-ci && npm run test"
    ;;
  *)
    echo "Usage: $0 {yamllint|build|lint|test}"
    exit 1
    ;;
esac