#!/bin/bash
# Script para limpiar y ejecutar DataSphere desde cero

set -e

echo -e "\n=========================================="
echo -e "          PLATAFORMA DATASPHERE           "
echo -e "==========================================\n"

echo "[1/4] Apagando contenedores activos y borrando volúmenes temporales..."
docker compose down -v --remove-orphans

echo "[2/4] Limpiando imágenes antiguas, redes y caché inútil de Docker..."
docker system prune -f

echo "[3/4] Construyendo las imágenes de Docker (Frontend, Backend, etc.)..."
docker compose build

echo "[4/4] Lanzando DataSphere..."
docker compose up -d

echo -e "\n=========================================="
echo -e "          EJECUCIÓN FINALIZADA           "
echo -e "  Frontend disponible en: http://localhost:5173"
echo -e "  Backend disponible en:  http://localhost:3000"
echo -e "==========================================\n"
