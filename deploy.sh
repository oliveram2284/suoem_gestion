#!/bin/bash

# Script de despliegue para SUOEM Sistema de Gestión
# Autor: GitHub Copilot
# Fecha: $(date)

set -e

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}🐳 SUOEM Sistema de Gestión - Despliegue Docker${NC}"
echo "=================================================="

# Función para logging
log() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Verificar que Docker esté instalado
if ! command -v docker &> /dev/null; then
    error "Docker no está instalado. Por favor instala Docker primero."
    exit 1
fi

if ! command -v docker-compose &> /dev/null; then
    error "Docker Compose no está instalado. Por favor instala Docker Compose primero."
    exit 1
fi

# Verificar archivos necesarios
if [ ! -f "docker-compose.yml" ]; then
    error "No se encontró el archivo docker-compose.yml"
    exit 1
fi

if [ ! -f ".env.docker" ]; then
    error "No se encontró el archivo .env.docker"
    exit 1
fi

# Función de ayuda
show_help() {
    echo "Uso: $0 [COMANDO] [OPCIONES]"
    echo ""
    echo "Comandos disponibles:"
    echo "  build       Construir las imágenes Docker"
    echo "  up          Levantar los servicios"
    echo "  down        Detener los servicios"
    echo "  restart     Reiniciar los servicios"
    echo "  logs        Mostrar logs de los servicios"
    echo "  shell       Abrir shell en el contenedor de la aplicación"
    echo "  migrate     Ejecutar migraciones de Laravel"
    echo "  seed        Ejecutar seeders de Laravel"
    echo "  cache       Limpiar cache de Laravel"
    echo "  status      Mostrar estado de los contenedores"
    echo "  help        Mostrar esta ayuda"
    echo ""
    echo "Opciones:"
    echo "  -d, --detach    Ejecutar en segundo plano"
    echo "  -f, --force     Forzar reconstrucción"
}

# Función para construir
build_images() {
    log "Construyendo imágenes Docker..."

    if [ "$1" == "--force" ] || [ "$1" == "-f" ]; then
        docker-compose build --no-cache
    else
        docker-compose build
    fi

    log "Imágenes construidas exitosamente"
}

# Función para levantar servicios
start_services() {
    log "Iniciando servicios Docker..."

    if [ "$1" == "--detach" ] || [ "$1" == "-d" ]; then
        docker-compose up -d
    else
        docker-compose up
    fi
}

# Función para detener servicios
stop_services() {
    log "Deteniendo servicios Docker..."
    docker-compose down
    log "Servicios detenidos"
}

# Función para reiniciar servicios
restart_services() {
    log "Reiniciando servicios Docker..."
    docker-compose restart
    log "Servicios reiniciados"
}

# Función para mostrar logs
show_logs() {
    if [ -n "$1" ]; then
        docker-compose logs -f "$1"
    else
        docker-compose logs -f
    fi
}

# Función para abrir shell
open_shell() {
    log "Abriendo shell en el contenedor de la aplicación..."
    docker-compose exec app /bin/sh
}

# Función para ejecutar migraciones
run_migrations() {
    log "Ejecutando migraciones de Laravel..."
    docker-compose exec app php artisan migrate --force
    log "Migraciones completadas"
}

# Función para ejecutar seeders
run_seeders() {
    log "Ejecutando seeders de Laravel..."
    docker-compose exec app php artisan db:seed --force
    log "Seeders completados"
}

# Función para limpiar cache
clear_cache() {
    log "Limpiando cache de Laravel..."
    docker-compose exec app php artisan cache:clear
    docker-compose exec app php artisan config:clear
    docker-compose exec app php artisan route:clear
    docker-compose exec app php artisan view:clear
    log "Cache limpiado"
}

# Función para mostrar estado
show_status() {
    log "Estado de los contenedores:"
    docker-compose ps
    echo ""
    log "Recursos utilizados:"
    docker-compose top
}

# Función de setup inicial
initial_setup() {
    log "Configuración inicial del proyecto..."

    # Copiar archivos de configuración si no existen
    if [ ! -f ".env" ]; then
        cp .env.docker .env
        log "Archivo .env creado desde .env.docker"
    fi

    # Construir imágenes
    build_images --force

    # Levantar servicios
    start_services --detach

    # Esperar a que los servicios estén listos
    log "Esperando a que los servicios estén listos..."
    sleep 30

    # Ejecutar migraciones
    run_migrations

    log "Setup inicial completado!"
    log "La aplicación está disponible en: http://localhost:8000"
    log "phpMyAdmin está disponible en: http://localhost:8080"
}

# Procesar argumentos
case "$1" in
    "build")
        build_images "$2"
        ;;
    "up")
        start_services "$2"
        ;;
    "down")
        stop_services
        ;;
    "restart")
        restart_services
        ;;
    "logs")
        show_logs "$2"
        ;;
    "shell")
        open_shell
        ;;
    "migrate")
        run_migrations
        ;;
    "seed")
        run_seeders
        ;;
    "cache")
        clear_cache
        ;;
    "status")
        show_status
        ;;
    "setup")
        initial_setup
        ;;
    "help"|"--help"|"-h")
        show_help
        ;;
    "")
        warn "No se especificó ningún comando"
        show_help
        exit 1
        ;;
    *)
        error "Comando desconocido: $1"
        show_help
        exit 1
        ;;
esac
