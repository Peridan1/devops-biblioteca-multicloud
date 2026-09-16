#!/usr/bin/env bash
# ==============================================================================
# Script: cleanup-all.sh
# Objetivo: Desprovisionar e remover todos os recursos para zerar cobranças (FinOps)
# Equipe: Daniel Satel Pereira, Felipe Pestana e Kellton Felipe
# ==============================================================================
set -e

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "============================================================"
echo "==> ROTINA DE LIMPEZA E DESPROVISIONAMENTO (FINOPS)"
echo "============================================================"

# 1. Limpeza de recursos locais
echo "1. Limpando containers locais..."
docker rm -f biblioteca-local 2>/dev/null || true

# 2. Limpeza dos objetos Kubernetes no cluster ativo
echo "2. Excluindo manifestos do Kubernetes..."
kubectl delete -f "$DIR/k8s/3-service.yaml" --ignore-not-found=true 2>/dev/null || true
kubectl delete -f "$DIR/k8s/3-service-nodeport.yaml" --ignore-not-found=true 2>/dev/null || true
kubectl delete -f "$DIR/k8s/2-deployment.yaml" --ignore-not-found=true 2>/dev/null || true
kubectl delete -f "$DIR/k8s/1-secret.yaml" --ignore-not-found=true 2>/dev/null || true

echo ""
echo "============================================================"
echo "==> LEMBRETE CRÍTICO: DELEÇÃO DE CLUSTERS NAS NUVENS:"
echo "============================================================"
echo "GCP (GKE):"
echo "  gcloud container clusters delete biblioteca --region us-central1 --quiet"
echo ""
echo "Azure (AKS):"
echo "  az group delete --name rg-biblioteca --yes --no-wait"
echo ""
echo "VPS DigitalOcean:"
echo "  /usr/local/bin/k3s-uninstall.sh"
echo "  (No painel da DigitalOcean: Destruir o Droplet e IPs flutuantes)"
echo "============================================================"
