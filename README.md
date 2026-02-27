# Monitoreo de Actuadores Automotrices - IIOT

**ACT 6: Practica 6 - Pipeline CI/CD**
Universidad Tecnologica de Tamaulipas Norte
Ingenieria en Desarrollo y Gestion de Software

## Equipo
- Ezequiel Flores Ortiz
- Perla Monserrat Espinoza Cruz
- Luis Daniel Villanueva Vazquez
- Jose Emiliano Hernandez Serrato
- Brandon Ramon Gonzalez Sanchez
- Jesus Aldair Cepeda Garcia

---

## Estructura del Repositorio

```
monitoreo-actuadores/
├── .github/
│   └── workflows/
│       └── pipeline.yml          # Script del flujo CI/CD
├── scripts/
│   ├── tests/
│   │   ├── unitarias.test.js     # Pruebas unitarias
│   │   ├── integracion.test.js   # Pruebas de integracion
│   │   └── smoke-test.sh         # Pruebas de humo post-despliegue
│   ├── deploy/
│   │   ├── deploy.sh             # Script de despliegue Blue-Green
│   │   ├── rollback.sh           # Script de rollback automatico
│   │   └── health-check.sh       # Verificacion de salud
│   └── docker/
│       ├── Dockerfile.backend    # Imagen del backend Node.js
│       ├── Dockerfile.frontend   # Imagen del frontend React
│       └── docker-compose.yml    # Orquestacion de servicios
├── src/                          # Codigo fuente
└── README.md
```

---

## Pipeline CI/CD

El pipeline se activa automaticamente en cada `push` a `develop` o `main`:

```
[test] → [build] → [deploy-staging] → [test-staging] → [deploy-production]
```

| Job | Descripcion |
|-----|-------------|
| `test` | Pruebas unitarias, integracion, lint y escaneo de seguridad |
| `build` | Construccion y publicacion de imagenes Docker |
| `deploy-staging` | Despliegue automatico al entorno de staging |
| `test-staging` | Pruebas de humo en staging |
| `deploy-production` | Despliegue Blue-Green a produccion |

---

## Scripts de Pruebas

### Pruebas Unitarias
```bash
npm run test:unit
# Archivo: scripts/tests/unitarias.test.js
```

### Pruebas de Integracion
```bash
npm run test:integration
# Archivo: scripts/tests/integracion.test.js
```

### Pruebas de Humo (post-despliegue)
```bash
chmod +x scripts/tests/smoke-test.sh
./scripts/tests/smoke-test.sh staging
./scripts/tests/smoke-test.sh production
```

---

## Scripts de Despliegue

### Desplegar
```bash
chmod +x scripts/deploy/deploy.sh
./scripts/deploy/deploy.sh staging <SHA>
./scripts/deploy/deploy.sh production <SHA>
```

### Rollback
```bash
chmod +x scripts/deploy/rollback.sh
./scripts/deploy/rollback.sh production <version_anterior>
```

### Health Check
```bash
chmod +x scripts/deploy/health-check.sh
./scripts/deploy/health-check.sh production
```

---

## Levantar con Docker Compose

```bash
# Copiar variables de entorno
cp .env.example .env

# Levantar todos los servicios
docker-compose -f scripts/docker/docker-compose.yml up -d

# Ver logs
docker-compose -f scripts/docker/docker-compose.yml logs -f
```

### Servicios disponibles
| Servicio | Puerto | Descripcion |
|----------|--------|-------------|
| Backend API | 3000 | API REST Node.js |
| Frontend | 80 | Interfaz React |
| PostgreSQL | 5432 | Base de datos |
| Mosquitto MQTT | 1883 | Broker IoT |
| Prometheus | 9090 | Metricas |
| Grafana | 3001 | Dashboards |

---

## Secrets requeridos en GitHub

| Secret | Descripcion |
|--------|-------------|
| `DOCKER_USERNAME` | Usuario de Docker Hub |
| `DOCKER_TOKEN` | Token de acceso Docker Hub |
| `SSH_PRIVATE_KEY` | Llave SSH para servidores |

---

*Reynosa, Tamaulipas - Febrero 2026*
# monitoreo-actuadores
