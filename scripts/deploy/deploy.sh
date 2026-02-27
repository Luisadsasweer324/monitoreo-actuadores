#!/bin/bash
# Script de despliegue Blue-Green
# Uso: ./deploy.sh [staging|production] [SHA_VERSION]

ENVIRONMENT=$1
VERSION=$2

if [ -z "$ENVIRONMENT" ] || [ -z "$VERSION" ]; then
  echo "Uso: $0 [staging|production] [version]"
  exit 1
fi

echo "=========================================="
echo "  Iniciando despliegue en $ENVIRONMENT"
echo "  Version: $VERSION"
echo "=========================================="

cd /opt/monitoreo-actuadores

# Leer color activo actual (blue o green)
if [ -f current_color.txt ]; then
  CURRENT_COLOR=$(cat current_color.txt)
else
  CURRENT_COLOR="blue"
fi

# Determinar nuevo color
if [ "$CURRENT_COLOR" == "blue" ]; then
  NEW_COLOR="green"
  NEW_PORT=3001
else
  NEW_COLOR="blue"
  NEW_PORT=3000
fi

echo "Color activo: $CURRENT_COLOR"
echo "Desplegando en: $NEW_COLOR (puerto $NEW_PORT)"

# Actualizar imagenes en docker-compose del nuevo entorno
sed -i "s|image: monitoreo-backend:.*|image: monitoreo-backend:$VERSION|g" docker-compose.$NEW_COLOR.yml
sed -i "s|image: monitoreo-frontend:.*|image: monitoreo-frontend:$VERSION|g" docker-compose.$NEW_COLOR.yml

# Iniciar nuevo entorno
echo "Levantando entorno $NEW_COLOR..."
docker-compose -p monitoreo_$NEW_COLOR -f docker-compose.$NEW_COLOR.yml up -d

# Esperar que el nuevo entorno este listo
echo "Esperando que el entorno este saludable..."
sleep 30

# Verificar salud del nuevo entorno
HEALTH=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:$NEW_PORT/api/health)

if [ $HEALTH -eq 200 ]; then
  echo "✅ Nuevo entorno $NEW_COLOR saludable"

  # Redirigir trafico al nuevo entorno
  echo "Redirigiendo trafico a $NEW_COLOR..."
  # Actualizar nginx o load balancer
  sed -i "s|proxy_pass http://monitoreo_$CURRENT_COLOR|proxy_pass http://monitoreo_$NEW_COLOR|g" /etc/nginx/conf.d/app.conf
  nginx -s reload

  # Guardar nuevo color activo
  echo $NEW_COLOR > current_color.txt

  # Detener entorno anterior
  echo "Deteniendo entorno anterior $CURRENT_COLOR..."
  docker-compose -p monitoreo_$CURRENT_COLOR down

  echo "✅ Despliegue completado exitosamente en $ENVIRONMENT"
  echo "Version activa: $VERSION en entorno $NEW_COLOR"
else
  echo "❌ El nuevo entorno no paso la verificacion de salud"
  echo "Realizando rollback automatico..."
  docker-compose -p monitoreo_$NEW_COLOR down
  exit 1
fi
