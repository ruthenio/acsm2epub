#!/usr/bin/env bash
# Converte um arquivo .pdf em EPUB usando o Calibre (ebook-convert).
# Uso: pdf2epub.sh caminho/para/livro.pdf [pasta_de_saida]
set -euo pipefail

PDF="$1"
OUTDIR="${2:-$(dirname "$PDF")}"

if [ ! -f "$PDF" ]; then
    echo "Arquivo .pdf não encontrado: $PDF" >&2
    exit 1
fi

if ! command -v ebook-convert >/dev/null 2>&1; then
    echo "ebook-convert (Calibre) não encontrado no PATH." >&2
    exit 1
fi

BASENAME="$(basename "${PDF%.*}")"
EPUB="$OUTDIR/$BASENAME.epub"

echo "Convertendo PDF em EPUB: $PDF -> $EPUB"
ebook-convert "$PDF" "$EPUB"

echo "Pronto: $EPUB"
