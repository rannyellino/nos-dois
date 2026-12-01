#!/usr/bin/env bash
# Baixa o binário do PocketBase, na versão fixada, para backend/ da máquina atual (dev ou VPS).
# A versão é a mesma nos dois ambientes: o PocketBase é pré-1.0 e quebra compatibilidade entre versões.
# Uso: bash scripts/get-pocketbase.sh [os] [arch]   (padrão: detecta a máquina)
set -euo pipefail

PB_VERSION="0.40.6"

cd "$(dirname "$0")/.."

os="${1:-}"
arch="${2:-}"
if [ -z "$os" ]; then
  case "$(uname -s)" in
    Linux*) os=linux ;;
    Darwin*) os=darwin ;;
    MINGW*|MSYS*|CYGWIN*) os=windows ;;
    *) echo "SO não suportado: $(uname -s)" >&2; exit 1 ;;
  esac
fi
if [ -z "$arch" ]; then
  case "$(uname -m)" in
    x86_64|amd64) arch=amd64 ;;
    aarch64|arm64) arch=arm64 ;;
    *) echo "Arquitetura não suportada: $(uname -m)" >&2; exit 1 ;;
  esac
fi

zip="pocketbase_${PB_VERSION}_${os}_${arch}.zip"
url="https://github.com/pocketbase/pocketbase/releases/download/v${PB_VERSION}/${zip}"

echo "Baixando $url"
curl -fsSL -o "$zip" "$url"
tmp="$(mktemp -d)"
unzip -q -o "$zip" -d "$tmp"
mv -f "$tmp"/pocketbase* .
rm -rf "$tmp" "$zip"
chmod +x pocketbase 2>/dev/null || true
./pocketbase --version 2>/dev/null || ./pocketbase.exe --version
