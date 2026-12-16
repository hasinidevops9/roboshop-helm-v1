#!/usr/bin/env bash
# Install or render Roboshop for one environment directory.
# Usage:
#   ./install.sh dev
#   ./install.sh dev template
#   ./install.sh qa
set -euo pipefail

ENV_NAME="${1:-}"
MODE="${2:-install}"

if [[ -z "${ENV_NAME}" ]]; then
  echo "usage: ./install.sh <env> [install|template]" >&2
  echo "example: ./install.sh dev" >&2
  exit 1
fi

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

case "${MODE}" in
  install) target="install" ;;
  template) target="template" ;;
  *)
    echo "mode must be install or template" >&2
    exit 1
    ;;
esac

exec make -C "${ROOT}" ENV="${ENV_NAME}" "${target}"
