#!/bin/bash
# Script de pruebas de humo post-despliegue

ENVIRONMENT=$1

if [ -z "$ENVIRONMENT" ]; then
  echo "Uso: $0 [staging|production]"
  exit 1
fi

# Configurar URLs segun entorno
if [ "$ENVIRONMENT" == "staging" ]; then
  BASE_URL="http://staging.monitoreo-actuadores.com"
elif [ "$ENVIRONMENT" == "production" ]; then
  BASE_URL="http://monitoreo-actuadores.com"
else
  echo "Entorno no valido. Usar staging o production"
  exit 1
fi

echo "=== Ejecutando pruebas de humo en $ENVIRONMENT ==="

# 1. Verificar que la API responde
echo "Verificando API..."
API_RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" $BASE_URL/api/health)
if [ $API_RESPONSE -eq 200 ]; then
  echo "✅ API saludable"
else
  echo "❌ API no responde (codigo: $API_RESPONSE)"
  exit 1
fi

# 2. Verificar conexion a MQTT
echo "Verificando broker MQTT..."
nc -z -w5 mqtt-server 1883
if [ $? -eq 0 ]; then
  echo "✅ Broker MQTT accesible"
else
  echo "❌ Broker MQTT no responde"
  exit 1
fi

# 3. Verificar base de datos
echo "Verificando base de datos..."
DB_RESPONSE=$(curl -s $BASE_URL/api/db-status)
if [[ $DB_RESPONSE == *"connected"* ]]; then
  echo "✅ Base de datos conectada"
else
  echo "❌ Problemas con base de datos"
  exit 1
fi

# 4. Verificar recepcion de datos IIOT (simulado)
echo "Simulando envio de datos IIOT..."
TEST_DATA='{"id_maquina":"TESTSMOKE","temperatura":45,"vibracion":0.1,"corriente":1.5}'
SEND_RESPONSE=$(curl -s -X POST -H "Content-Type: application/json" -d "$TEST_DATA" $BASE_URL/api/datos)
if [[ $SEND_RESPONSE == *"recibidos"* ]]; then
  echo "✅ Datos IIOT recibidos correctamente"
else
  echo "❌ Error al recibir datos IIOT"
  exit 1
fi

echo "=== Todas las pruebas de humo pasaron exitosamente ==="
