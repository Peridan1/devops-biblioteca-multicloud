#!/usr/bin/env bash
# ==============================================================================
# Script: deploy-k8s.sh
# Objetivo: Aplicar os manifestos Kubernetes no cluster atual
# Uso: ./scripts/deploy-k8s.sh [cloud|vps]
# Equipe: Daniel Satel Pereira, Felipe Pestana e Kellton Felipe
# ==============================================================================
set -e

MODE="${1:-cloud}"
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "============================================================"
echo "==> Aplicando Manifestos no Cluster Kubernetes Atual"
echo "==> Contexto ativo: $(kubectl config current-context 2>/dev/null || echo 'Contexto local/k3s')"
echo "==> Modo: $MODE (cloud = LoadBalancer, vps = NodePort)"
echo "============================================================"

echo "1/3 Aplicando Secret..."
kubectl apply -f "$DIR/k8s/1-secret.yaml"

echo "2/3 Aplicando Deployment..."
kubectl apply -f "$DIR/k8s/2-deployment.yaml"

if [ "$MODE" = "vps" ]; then
    echo "3/3 Aplicando Service NodePort (porta 30080)..."
    kubectl apply -f "$DIR/k8s/3-service-nodeport.yaml"
else
    echo "3/3 Aplicando Service LoadBalancer..."
    kubectl apply -f "$DIR/k8s/3-service.yaml"
fi

echo ""
echo "==> Acompanhando status do rollout..."
kubectl rollout status deployment/biblioteca

echo ""
echo "==> Status dos recursos criados:"
kubectl get pods -l app=biblioteca -o wide
kubectl get services -l app=biblioteca
