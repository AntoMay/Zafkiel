#!/usr/bin/env bash
# Build/paket Plasma widget Zafkiel Clock.
# Penggunaan:
#   ./build.sh            # buat paket .plasmoid ke dist/
#   ./build.sh install    # paket + install/upgrade ke Plasma (user)
#   ./build.sh uninstall  # hapus widget dari Plasma
#   ./build.sh run        # uji dengan plasmawindowed/plasmoidviewer
set -euo pipefail

cd "$(dirname "$0")"

WIDGET_ID="$(python3 -c "import json; print(json.load(open('plasma-widget/metadata.json'))['KPlugin']['Id'])")"
WIDGET_DIR="plasma-widget"
VERSION="$(python3 -c "import json; print(json.load(open('${WIDGET_DIR}/metadata.json'))['KPlugin']['Version'])")"
DIST_DIR="dist"
PLASMOID="${DIST_DIR}/${WIDGET_ID}-v${VERSION}.plasmoid"

find_kpkg() {
  command -v kpackagetool6 2>/dev/null \
    || command -v kpackagetool5 2>/dev/null \
    || command -v plasmapkg2 2>/dev/null \
    || true
}

package() {
  mkdir -p "$DIST_DIR"
  rm -f "$PLASMOID"
  (cd "$WIDGET_DIR" && zip -r "../$PLASMOID" . -x '*.swp' -x '*~' -x '__pycache__/*')
  echo
  echo "Paket dibuat: $PLASMOID"
  ls -lh "$PLASMOID"
}

cmd_install() {
  package
  local kpkg
  kpkg="$(find_kpkg)"
  if [ -z "$kpkg" ]; then
    echo "Error: kpackagetool6/kpackagetool5/plasmapkg2 tidak ditemukan." >&2
    exit 1
  fi
  if "$kpkg" --type Plasma/Applet --show "$WIDGET_ID" >/dev/null 2>&1; then
    echo "Widget sudah terpasang, melakukan upgrade..."
    "$kpkg" --type Plasma/Applet --upgrade "$PLASMOID"
  else
    "$kpkg" --type Plasma/Applet --install "$PLASMOID"
  fi
  echo "Selesai. Tambahkan widget 'Zafkiel Clock' dari widget picker."
}

cmd_uninstall() {
  local kpkg
  kpkg="$(find_kpkg)"
  if [ -z "$kpkg" ]; then
    echo "Error: kpackagetool6/kpackagetool5/plasmapkg2 tidak ditemukan." >&2
    exit 1
  fi
  "$kpkg" --type Plasma/Applet --remove "$WIDGET_ID"
}

cmd_run() {
  package
  if command -v plasmawindowed >/dev/null 2>&1; then
    exec plasmawindowed "$WIDGET_ID"
  elif command -v plasmoidviewer >/dev/null 2>&1; then
    exec plasmoidviewer -a "$WIDGET_DIR"
  else
    echo "Error: plasmawindowed/plasmoidviewer tidak ditemukan." >&2
    exit 1
  fi
}

case "${1:-package}" in
  package|build|"") package ;;
  install) cmd_install ;;
  uninstall|remove) cmd_uninstall ;;
  run) cmd_run ;;
  *)
    echo "Penggunaan: $0 [package|install|uninstall|run]" >&2
    exit 2
    ;;
esac
