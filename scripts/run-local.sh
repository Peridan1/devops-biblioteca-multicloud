#!/usr/bin/env bash
# ==============================================================================
# Script: run-local.sh
# Objetivo: Executar o container localmente para validação pré-nuvem
# Equipe: Daniel Satel Pereira, Felipe Pestana e Kellton Felipe
# ==============================================================================
set -e

CONTAINER_NAME="biblioteca-local"
PORT="8080"
SECRET_JWT="unialfa-cloud-devops-jwt-secret-key-256bits-super-segura-2026"

echo "============================================================"
echo "==> Verificando container existente..."
echo "============================================================"
if docker ps -a --format '{{.Names}}' | grep -Eq "^${CONTAINER_NAME}\$"; then
    echo "Removendo container anterior '$CONTAINER_NAME'..."
    docker rm -f "$CONTAINER_NAME"
fi

echo ""
echo "==> Iniciando container '$CONTAINER_NAME' na porta $PORT..."
docker run -d \
  --name "$CONTAINER_NAME" \
  -p "$PORT:8080" \
  -e API_SECURITY_TOKEN_SECRET="$SECRET_JWT" \
  devperidan/biblioteca:1.0

echo ""
echo "==> Aguardando inicialização do Spring Boot..."
MAX_TRIES=30
COUNT=0
until [ $COUNT -ge $MAX_TRIES ]; do
    HTTP_STATUS=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:$PORT/login || true)
    if [ "$HTTP_STATUS" = "200" ]; then
        break
    fi
    COUNT=$((COUNT + 1))
    echo "Tentativa $COUNT/$MAX_TRIES: aguardando subida da aplicação (status atual: $HTTP_STATUS)..."
    sleep 2
done

echo ""
echo "==> Logs finais do container:"
docker logs "$CONTAINER_NAME" | tail -n 15

if [ "$HTTP_STATUS" = "200" ]; then
    echo "============================================================"
    echo " [SUCESSO] Aplicação respondendo com HTTP 200 em /login!"
    echo " Acesse no seu navegador: http://localhost:8080/login"
    echo " Credenciais para teste: admin / admin  ou  user / user"
    echo "============================================================"
else
    echo "============================================================"
    echo " [ERRO] Tempo limite atingido. Verifique os logs com:"
    echo " docker logs -f $CONTAINER_NAME"
    echo "============================================================"
    exit 1
fi
