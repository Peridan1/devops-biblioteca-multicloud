#!/usr/bin/env bash
# ==============================================================================
# Script: build-local.sh
# Objetivo: Construir a imagem Docker utilizando multi-stage build
# Equipe: Daniel Satel Pereira, Felipe Pestana e Kellton Felipe
# ==============================================================================
set -e

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$DIR/biblioteca"

echo "============================================================"
echo "==> Iniciando Build Multi-Stage da imagem Docker..."
echo "==> Imagem alvo: devperidan/biblioteca:1.0 e biblioteca:1.0"
echo "============================================================"

docker build -t devperidan/biblioteca:1.0 -t biblioteca:1.0 .

echo ""
echo "==> Build concluído com sucesso!"
echo "==> Inspecionando imagens geradas:"
docker image ls devperidan/biblioteca:1.0
echo ""
echo "==> Camadas da imagem:"
docker history devperidan/biblioteca:1.0 | head -n 10
