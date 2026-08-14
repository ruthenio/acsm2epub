#!/usr/bin/env bash
# Converte um arquivo .acsm (Adobe/Kobo) em EPUB sem DRM.
# Uso: acsm2epub.sh caminho/para/URLLink.acsm [pasta_de_saida]
set -euo pipefail

GOUROU_DIR="$HOME/src/libgourou"
export LD_LIBRARY_PATH="$GOUROU_DIR"

ACSM="$1"
OUTDIR="${2:-$(dirname "$ACSM")}"

if [ ! -f "$ACSM" ]; then
    echo "Arquivo .acsm não encontrado: $ACSM" >&2
    exit 1
fi

if [ ! -f "$HOME/.config/adept/activation.xml" ]; then
    echo "Nenhum device ativado ainda, ativando um anônimo..."
    "$GOUROU_DIR/utils/adept_activate" -a
fi

echo "Baixando ePub protegido a partir do .acsm..."
"$GOUROU_DIR/utils/acsmdownloader" -f "$ACSM" -O "$OUTDIR"

# Pega o arquivo mais recente criado na pasta de saída (o que acabou de baixar)
shopt -s nullglob
CANDIDATES=("$OUTDIR"/*.epub "$OUTDIR"/*.pdf)
shopt -u nullglob
BOOK=""
if [ ${#CANDIDATES[@]} -gt 0 ]; then
    BOOK=$(ls -t "${CANDIDATES[@]}" | head -1)
fi

if [ -z "$BOOK" ]; then
    echo "Não encontrei o arquivo baixado em $OUTDIR" >&2
    exit 1
fi

echo "Removendo DRM de: $BOOK"
"$GOUROU_DIR/utils/adept_remove" "$BOOK"

echo "Pronto: $BOOK"
