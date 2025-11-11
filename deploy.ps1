# Script de despliegue para SUOEM Sistema de Gestión - Windows PowerShell
# Autor: GitHub Copilot

param(
    [Parameter(Position=0)]
    [string]$Command = "",

    [Parameter(Position=1)]
    [string]$Option = ""
)

# Colores para output
$Red = "Red"
$Green = "Green"
$Yellow = "Yellow"
$Blue = "Blue"

function Write-Info {
    param([string]$Message)
    Write-Host "[INFO] $Message" -ForegroundColor $Green
}

function Write-Warning {
    param([string]$Message)
    Write-Host "[WARN] $Message" -ForegroundColor $Yellow
}

function Write-Error {
    param([string]$Message)
    Write-Host "[ERROR] $Message" -ForegroundColor $Red
}

function Write-Title {
    param([string]$Title)
    Write-Host $Title -ForegroundColor $Blue
}

Write-Title "🐳 SUOEM Sistema de Gestión - Despliegue Docker"
Write-Title "=================================================="

# Verificar que Docker esté instalado
if (!(Get-Command docker -ErrorAction SilentlyContinue)) {
    Write-Error "Docker no está instalado. Por favor instala Docker Desktop primero."
    exit 1
}

if (!(Get-Command docker-compose -ErrorAction SilentlyContinue)) {
    Write-Error "Docker Compose no está instalado. Por favor instala Docker Compose primero."
    exit 1
}

# Verificar archivos necesarios
if (!(Test-Path "docker-compose.yml")) {
    Write-Error "No se encontró el archivo docker-compose.yml"
    exit 1
}

if (!(Test-Path ".env.docker")) {
    Write-Error "No se encontró el archivo .env.docker"
    exit 1
}

function Show-Help {
    Write-Host "Uso: .\deploy.ps1 [COMANDO] [OPCIONES]"
    Write-Host ""
    Write-Host "Comandos disponibles:"
    Write-Host "  build       Construir las imágenes Docker"
    Write-Host "  up          Levantar los servicios"
    Write-Host "  down        Detener los servicios"
    Write-Host "  restart     Reiniciar los servicios"
    Write-Host "  logs        Mostrar logs de los servicios"
    Write-Host "  shell       Abrir shell en el contenedor de la aplicación"
    Write-Host "  migrate     Ejecutar migraciones de Laravel"
    Write-Host "  seed        Ejecutar seeders de Laravel"
    Write-Host "  cache       Limpiar cache de Laravel"
    Write-Host "  status      Mostrar estado de los contenedores"
    Write-Host "  setup       Configuración inicial completa"
    Write-Host "  help        Mostrar esta ayuda"
    Write-Host ""
    Write-Host "Opciones:"
    Write-Host "  -d, --detach    Ejecutar en segundo plano"
    Write-Host "  -f, --force     Forzar reconstrucción"
}

function Build-Images {
    param([string]$Force)

    Write-Info "Construyendo imágenes Docker..."

    if ($Force -eq "--force" -or $Force -eq "-f") {
        docker-compose build --no-cache
    } else {
        docker-compose build
    }

    if ($LASTEXITCODE -eq 0) {
        Write-Info "Imágenes construidas exitosamente"
    } else {
        Write-Error "Error al construir las imágenes"
        exit 1
    }
}

function Start-Services {
    param([string]$Detach)

    Write-Info "Iniciando servicios Docker..."

    if ($Detach -eq "--detach" -or $Detach -eq "-d") {
        docker-compose up -d
    } else {
        docker-compose up
    }
}

function Stop-Services {
    Write-Info "Deteniendo servicios Docker..."
    docker-compose down

    if ($LASTEXITCODE -eq 0) {
        Write-Info "Servicios detenidos"
    } else {
        Write-Error "Error al detener los servicios"
    }
}

function Restart-Services {
    Write-Info "Reiniciando servicios Docker..."
    docker-compose restart

    if ($LASTEXITCODE -eq 0) {
        Write-Info "Servicios reiniciados"
    } else {
        Write-Error "Error al reiniciar los servicios"
    }
}

function Show-Logs {
    param([string]$Service)

    if ($Service) {
        docker-compose logs -f $Service
    } else {
        docker-compose logs -f
    }
}

function Open-Shell {
    Write-Info "Abriendo shell en el contenedor de la aplicación..."
    docker-compose exec app /bin/sh
}

function Run-Migrations {
    Write-Info "Ejecutando migraciones de Laravel..."
    docker-compose exec app php artisan migrate --force

    if ($LASTEXITCODE -eq 0) {
        Write-Info "Migraciones completadas"
    } else {
        Write-Error "Error al ejecutar las migraciones"
    }
}

function Run-Seeders {
    Write-Info "Ejecutando seeders de Laravel..."
    docker-compose exec app php artisan db:seed --force

    if ($LASTEXITCODE -eq 0) {
        Write-Info "Seeders completados"
    } else {
        Write-Error "Error al ejecutar los seeders"
    }
}

function Clear-Cache {
    Write-Info "Limpiando cache de Laravel..."
    docker-compose exec app php artisan cache:clear
    docker-compose exec app php artisan config:clear
    docker-compose exec app php artisan route:clear
    docker-compose exec app php artisan view:clear

    if ($LASTEXITCODE -eq 0) {
        Write-Info "Cache limpiado"
    } else {
        Write-Error "Error al limpiar el cache"
    }
}

function Show-Status {
    Write-Info "Estado de los contenedores:"
    docker-compose ps
    Write-Host ""
    Write-Info "Recursos utilizados:"
    docker-compose top
}

function Initial-Setup {
    Write-Info "Configuración inicial del proyecto..."

    # Copiar archivos de configuración si no existen
    if (!(Test-Path ".env")) {
        Copy-Item ".env.docker" ".env"
        Write-Info "Archivo .env creado desde .env.docker"
    }

    # Construir imágenes
    Build-Images "--force"

    # Levantar servicios
    Start-Services "--detach"

    # Esperar a que los servicios estén listos
    Write-Info "Esperando a que los servicios estén listos..."
    Start-Sleep -Seconds 30

    # Ejecutar migraciones
    Run-Migrations

    Write-Info "Setup inicial completado!"
    Write-Info "La aplicación está disponible en: http://localhost:8000"
    Write-Info "phpMyAdmin está disponible en: http://localhost:8080"
}

# Procesar comandos
switch ($Command.ToLower()) {
    "build" {
        Build-Images $Option
    }
    "up" {
        Start-Services $Option
    }
    "down" {
        Stop-Services
    }
    "restart" {
        Restart-Services
    }
    "logs" {
        Show-Logs $Option
    }
    "shell" {
        Open-Shell
    }
    "migrate" {
        Run-Migrations
    }
    "seed" {
        Run-Seeders
    }
    "cache" {
        Clear-Cache
    }
    "status" {
        Show-Status
    }
    "setup" {
        Initial-Setup
    }
    "help" {
        Show-Help
    }
    "" {
        Write-Warning "No se especificó ningún comando"
        Show-Help
        exit 1
    }
    default {
        Write-Error "Comando desconocido: $Command"
        Show-Help
        exit 1
    }
}
