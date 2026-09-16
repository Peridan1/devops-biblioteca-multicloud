#!/usr/bin/env bash
# ==============================================================================
# Script: push-dockerhub.sh
# Objetivo: Realizar login e envio (push) da imagem para o Docker Hub
# Equipe: Daniel Satel Pereira, Felipe Pestana e Kellton Felipe
# ==============================================================================
set -e

IMAGE="devperidan/biblioteca:1.0"

echo "============================================================"
echo "==> Publicação da imagem no Docker Hub: $IMAGE"
echo "============================================================"
echo "Por favor, autentique-se com sua conta Docker Hub se ainda não o fez:"
echo "Comando: docker login"
echo ""

docker login -u devperidan

echo ""
echo "==> Enviando imagem $IMAGE para o Docker Hub..."
docker push "$IMAGE"

echo ""
echo "============================================================"
echo "==> Imagem publicada com sucesso em:"
echo "==> https://hub.docker.com/r/devperidan/biblioteca"
echo "============================================================"
