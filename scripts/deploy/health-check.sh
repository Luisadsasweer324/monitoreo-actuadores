#!/bin/bash
# Script de verificacion de salud post-despliegue
# Uso: ./health-check.sh [staging|production]

ENVIRONMENT=$1
THRESHOLD_CPU=80
THRESHOLD_MEMORY=85
THRESHOLD_LATENCY=500

if [ -z "$ENVIRONMENT" ]; then
  echo "Uso: $0 [staging|production]"
  exit 1
fi

echo "🔍 Verificando salud del sistema en $ENVIRONMENT..."

# 1. Verificar que todos los contenedores estan corriendo
echo ""
echo "--- [1/4] Verificando contenedores ---"
RUNNING_CONTAINERS=$(docker ps --filter "status=running" --format "table {{.Names}}" | wc -l)
EXPECTED_CONTAINERS=6  # postgres, mosquitto, backend, frontend, prometheus, grafana

if [ $RUNNING_CONTAINERS -lt $EXPECTED_CONTAINERS ]; then
  echo "❌ No todos los contenedores estan corriendo ($RUNNING_CONTAINERS/$EXPECTED_CONTAINERS)"
  exit 1
fi
echo "✅ Todos los contenedores activos ($RUNNING_CONTAINERS/$EXPECTED_CONTAINERS)"

# 2. Verificar consumo de recursos
echo ""
echo "--- [2/4] Verificando recursos ---"
CPU_USAGE=$(docker stats --no-stream --format "{{.CPUPerc}}" | sed 's/%//' | awk '{s+=$1} END {print s}')
MEMORY_USAGE=$(docker stats --no-stream --format "{{.MemPerc}}" | sed 's/%//' | awk '{s+=$1} END {print s}')

if (( $(echo "$CPU_USAGE > $THRESHOLD_CPU" | bc -l) )); then
  echo "❌ Alto consumo de CPU: $CPU_USAGE%"
  exit 1
fi
echo "✅ CPU en limites normales: $CPU_USAGE%"

if (( $(echo "$MEMORY_USAGE > $THRESHOLD_MEMORY" | bc -l) )); then
  echo "❌ Alto consumo de memoria: $MEMORY_USAGE%"
  exit 1
fi
echo "✅ Memoria en limites normales: $MEMORY_USAGE%"

# 3. Verificar latencia de API
echo ""
echo "--- [3/4] Verificando latencia de API ---"
if [ "$ENVIRONMENT" == "production" ]; then
  URL="http://monitoreo-actuadores.com/api/health"
else
  URL="http://staging.monitoreo-actuadores.com/api/health"
fi

LATENCY=$(curl -o /dev/null -s -w '%{time_total}\n' $URL)
if (( $(echo "$LATENCY * 1000 > $THRESHOLD_LATENCY" | bc -l) )); then
  echo "❌ Latencia alta: $(echo "$LATENCY * 1000" | bc)ms (limite: ${THRESHOLD_LATENCY}ms)"
  exit 1
fi
echo "✅ Latencia aceptable: $(echo "$LATENCY * 1000" | bc)ms"

# 4. Verificar logs por errores criticos
echo ""
echo "--- [4/4] Verificando logs ---"
ERRORS=$(docker logs --tail 100 monitoreo-backend 2>&1 | grep -c "ERROR\|Exception")
if [ $ERRORS -gt 0 ]; then
  echo "❌ Se encontraron $ERRORS errores criticos en logs"
  docker logs --tail 20 monitoreo-backend 2>&1 | grep "ERROR\|Exception"
  exit 1
fi
echo "✅ Sin errores criticos en logs"

echo ""
echo "=========================================="
echo "✅ Todos los checks de salud pasaron exitosamente en $ENVIRONMENT"
echo "=========================================="
exit 0
