#!/bin/sh
set -e

# Validar variables de entorno requeridas
if [ -z "$VAULT_UPSTREAM" ] || [ -z "$PORT" ]; then
  echo "[ERROR] Faltan variables de entorno: VAULT_UPSTREAM=$VAULT_UPSTREAM, PORT=$PORT"
  exit 1
fi

# Sustituir variables de entorno en la plantilla nginx
# Variables usadas: ${VAULT_UPSTREAM}, ${PORT}
echo "[chumbo-vault-proxy] ──────────────────────────────────────────"
echo "[chumbo-vault-proxy] VAULT_UPSTREAM → ${VAULT_UPSTREAM}"
echo "[chumbo-vault-proxy] PORT → ${PORT}"
echo "[chumbo-vault-proxy] ──────────────────────────────────────────"

echo "[chumbo-vault-proxy] Generando configuración nginx..."
envsubst '${VAULT_UPSTREAM} ${PORT}' \
  < /etc/nginx/nginx.conf.template \
  > /etc/nginx/nginx.conf

echo "[chumbo-vault-proxy] Validando sintaxis nginx..."

# Validar sintaxis de nginx antes de iniciar
nginx -t

echo "[chumbo-vault-proxy] ──────────────────────────────────────────"
echo "[chumbo-vault-proxy] Iniciando nginx..."
echo "[chumbo-vault-proxy] Intentará conectar a:"
echo "[chumbo-vault-proxy]   - ${VAULT_UPSTREAM}:80 (principal)"
echo "[chumbo-vault-proxy]   - ${VAULT_UPSTREAM}:8000 (fallback)"
echo "[chumbo-vault-proxy]   - ${VAULT_UPSTREAM}:3000 (fallback)"
echo "[chumbo-vault-proxy] ──────────────────────────────────────────"
exec nginx -g 'daemon off;'
