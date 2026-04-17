#!/bin/sh
set -eu

export N8N_PORT="${PORT:-${N8N_PORT:-5678}}"

if [ -z "${WEBHOOK_URL:-}" ] && [ -n "${RENDER_EXTERNAL_URL:-}" ]; then
  export WEBHOOK_URL="${RENDER_EXTERNAL_URL}/"
fi

if [ -z "${N8N_EDITOR_BASE_URL:-}" ] && [ -n "${RENDER_EXTERNAL_URL:-}" ]; then
  export N8N_EDITOR_BASE_URL="${RENDER_EXTERNAL_URL}"
fi

if [ -z "${N8N_HOST:-}" ] && [ -n "${RENDER_EXTERNAL_URL:-}" ]; then
  export N8N_HOST="$(printf '%s' "${RENDER_EXTERNAL_URL}" | sed -e 's#^https\?://##' -e 's#/$##')"
fi

if [ -z "${N8N_PROTOCOL:-}" ] && [ -n "${RENDER_EXTERNAL_URL:-}" ]; then
  export N8N_PROTOCOL="$(printf '%s' "${RENDER_EXTERNAL_URL}" | sed -n 's#^\(https\?\)://.*#\1#p')"
fi

exec n8n start
