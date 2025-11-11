# SUOEM Sistema de Gestión - Configuración Docker

Este documento describe cómo configurar y desplegar el Sistema de Gestión SUOEM usando Docker.

## 🐳 Arquitectura del Sistema

El stack de Docker incluye los siguientes servicios:

- **app**: Aplicación Laravel con PHP 8.2, Nginx y supervisord
- **mysql**: Base de datos MySQL 8.0
- **redis**: Cache y sesiones con Redis 7
- **phpmyadmin**: Interfaz web para administrar MySQL

## 📋 Requisitos Previos

- Docker Desktop instalado
- Docker Compose instalado
- Al menos 2GB de RAM disponible
- Puertos 8000, 3306, 6379, 8080 disponibles

## 🚀 Inicio Rápido

### Windows (PowerShell)

```powershell
# Configuración inicial completa
.\deploy.ps1 setup

# O paso a paso:
.\deploy.ps1 build
.\deploy.ps1 up -d
.\deploy.ps1 migrate
```

### Linux/Mac (Bash)

```bash
# Dar permisos de ejecución
chmod +x deploy.sh

# Configuración inicial completa
./deploy.sh setup

# O paso a paso:
./deploy.sh build
./deploy.sh up -d
./deploy.sh migrate
```

## 📝 Comandos Disponibles

### Gestión de Contenedores

```bash
# Construir imágenes Docker
./deploy.sh build [--force]

# Iniciar servicios
./deploy.sh up [-d|--detach]

# Detener servicios
./deploy.sh down

# Reiniciar servicios
./deploy.sh restart

# Ver estado de contenedores
./deploy.sh status
```

### Gestión de la Aplicación

```bash
# Ver logs
./deploy.sh logs [servicio]

# Abrir shell en el contenedor
./deploy.sh shell

# Ejecutar migraciones
./deploy.sh migrate

# Ejecutar seeders
./deploy.sh seed

# Limpiar cache
./deploy.sh cache
```

## 🔧 Configuración

### Variables de Entorno

El archivo `.env.docker` contiene la configuración optimizada para Docker:

- **Base de datos**: MySQL en el contenedor `mysql`
- **Cache**: Redis en el contenedor `redis`
- **Sesiones**: Redis para mejor rendimiento
- **Logs**: Configurados para el entorno de producción

### Puertos Expuestos

- **8000**: Aplicación Laravel (Nginx)
- **3306**: MySQL (para conexiones externas)
- **6379**: Redis (para conexiones externas)
- **8080**: phpMyAdmin

### Volúmenes Persistentes

- `mysql_data`: Datos de MySQL
- `redis_data`: Datos de Redis
- `./storage`: Archivos de almacenamiento de Laravel
- `./bootstrap/cache`: Cache de Bootstrap de Laravel

## 🛠 Configuración Avanzada

### Escalabilidad

Para escalar los workers de Laravel:

```yaml
# En docker-compose.yml
services:
  app:
    deploy:
      replicas: 3
```

### Monitoreo

Los logs están configurados en `/var/log/supervisor/` dentro del contenedor:

- `nginx.log`: Logs de Nginx
- `php-fpm.log`: Logs de PHP-FPM
- `worker.log`: Logs de workers de Laravel

### Optimización de Rendimiento

#### PHP-FPM
- Configurado para manejo dinámico de procesos
- Máximo 50 procesos hijo
- Optimizado para aplicaciones Laravel

#### Nginx
- Compresión Gzip habilitada
- Cache de archivos estáticos (1 año)
- Headers de seguridad configurados
- Upload máximo: 100MB

#### MySQL
- InnoDB optimizado para contenedores
- Buffer pool: 256MB
- Charset: utf8mb4

## 🔒 Seguridad

### Configuraciones de Seguridad Implementadas

- Usuario no-root para PHP-FPM
- Headers de seguridad en Nginx
- Acceso denegado a archivos sensibles
- Variables de entorno separadas por ambiente

### Credenciales por Defecto

**MySQL:**
- Root: `root_password_2024`
- Usuario: `suoem    `
- Password: `suoem2025`

**phpMyAdmin:**
- Usuario: `suoem`
- Password: `suoem2025`

> ⚠️ **Importante**: Cambiar estas credenciales en producción

## 🐛 Solución de Problemas

### Problemas Comunes

**Error de permisos en storage/:**
```bash
./deploy.sh shell
chown -R www:www /var/www/storage
chmod -R 755 /var/www/storage
```

**Base de datos no conecta:**
```bash
# Verificar que MySQL esté funcionando
./deploy.sh logs mysql

# Reiniciar servicios
./deploy.sh restart
```

**Cache corrupta:**
```bash
./deploy.sh cache
```

### Logs de Diagnóstico

```bash
# Logs de todos los servicios
./deploy.sh logs

# Logs específicos
./deploy.sh logs app
./deploy.sh logs mysql
./deploy.sh logs redis
```

## 📊 Monitoreo y Mantenimiento

### Comandos de Mantenimiento

```bash
# Limpiar imágenes no utilizadas
docker system prune -a

# Ver uso de recursos
docker stats

# Backup de base de datos
docker-compose exec mysql mysqldump -u root -p sistema_gestion > backup.sql
```

### Health Checks

La aplicación incluye un endpoint de salud en `/health` que retorna `OK` si todo funciona correctamente.

## 🔄 Actualizaciones

### Actualizar la Aplicación

```bash
# Detener servicios
./deploy.sh down

# Reconstruir con cambios
./deploy.sh build --force

# Reiniciar servicios
./deploy.sh up -d

# Ejecutar migraciones si hay cambios en BD
./deploy.sh migrate
```

## 📞 Soporte

Para problemas o consultas:

1. Verificar logs: `./deploy.sh logs`
2. Revistar estado: `./deploy.sh status`
3. Consultar documentación de Laravel
4. Revisar configuración en `docker/`

---

**Desarrollado con ❤️ por el equipo INDEV**
