#!/bin/bash
# Script de rollback automatico
# Uso: ./rollback.sh [staging|production] [version_anterior]

ENVIRONMENT=$1
PREVIOUS_VERSION=$2

if [ -z "$ENVIRONMENT" ] || [ -z "$PREVIOUS_VERSION" ]; then
  echo "Uso: $0 [staging|production] [version_anterior]"
  exit 1
fi

echo "⚠️  Iniciando rollback en $ENVIRONMENT a version $PREVIOUS_VERSION"

cd /opt/monitoreo-actuadores

# Determinar color actual
CURRENT_COLOR=$(cat current_color.txt)

# Detener entorno actual problematico
echo "🔴 Deteniendo entorno $CURRENT_COLOR problematico..."
docker-compose -p monitoreo_$CURRENT_COLOR down

# Restaurar version anterior
sed -i "s|image: monitoreo-backend:.*|image: monitoreo-backend:$PREVIOUS_VERSION|g" docker-compose.yml
sed -i "s|image: monitoreo-frontend:.*|image: monitoreo-frontend:$PREVIOUS_VERSION|g" docker-compose.yml

# Iniciar version anterior
echo "🔄 Restaurando version $PREVIOUS_VERSION..."
docker-compose -p monitoreo_$CURRENT_COLOR up -d

# Verificar que la restauracion fue exitosa
sleep 20

if [ "$CURRENT_COLOR" == "blue" ]; then
  HEALTH_PORT=3000
else
  HEALTH_PORT=3001
fi

curl -f http://localhost:$HEALTH_PORT/api/health

if [ $? -eq 0 ]; then
  echo "✅ Rollback completado exitosamente"
  echo "Version activa: $PREVIOUS_VERSION"
else
  echo "❌ CRITICO: Rollback fallo. Intervencion manual requerida"
  exit 1
fi
