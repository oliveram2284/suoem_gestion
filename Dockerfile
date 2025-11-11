# Multi-stage build para Laravel con PHP 8.2 y Node.js
FROM node:20-alpine AS node-build

WORKDIR /app

# Copiar archivos de configuración de Node.js
COPY package*.json ./
COPY vite.config.js ./

# Instalar dependencias de Node.js
RUN npm ci

# Copiar recursos y construir assets
COPY resources/ resources/
RUN npm run build

# Etapa principal con PHP
FROM php:8.3-fpm

# Instalar dependencias del sistema
RUN apt-get update && apt-get install -y \
    git \
    curl \
    libpng-dev \
    libonig-dev \
    libxml2-dev \
    libfreetype6-dev \
    libjpeg62-turbo-dev \
    zip \
    unzip \
    nginx \
    supervisor \
    default-mysql-client \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Configurar y instalar extensiones de PHP
RUN docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install pdo_mysql mbstring exif pcntl bcmath gd

# Instalar phpredis (PECL) y dependencias de compilación, luego limpiarlas
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    pkg-config \
    && pecl install redis \
    && docker-php-ext-enable redis \
    && apt-get purge -y --auto-remove build-essential pkg-config \
    && rm -rf /var/lib/apt/lists/*

# Instalar Composer
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# Configurar usuario www-data (ya existe en Debian)
RUN usermod -u 1000 www-data && groupmod -g 1000 www-data

# Establecer directorio de trabajo
WORKDIR /var/www

# Copiar archivos de configuración de Composer
COPY composer.json composer.lock ./

# Instalar dependencias de PHP (sin scripts)
RUN composer install --no-scripts --no-autoloader --optimize-autoloader

# Copiar el código de la aplicación
COPY . .

# Copiar los assets construidos desde la etapa de Node.js
COPY --from=node-build /app/public/build ./public/build

# Configurar permisos
RUN chown -R www-data:www-data /var/www && \
    chmod -R 755 /var/www/storage && \
    chmod -R 755 /var/www/bootstrap/cache

# Generar autoloader optimizado
RUN composer dump-autoload --optimize

# Copiar configuraciones de nginx y supervisor
COPY docker/nginx.conf /etc/nginx/nginx.conf
COPY docker/supervisord.conf /etc/supervisor/conf.d/supervisord.conf
COPY docker/php-fpm.conf /usr/local/etc/php-fpm.d/www.conf

# Exponer puerto
EXPOSE 80

# Crear directorios necesarios
RUN mkdir -p /var/log/supervisor \
    && mkdir -p /var/log/nginx \
    && mkdir -p /run/nginx \
    && touch /var/log/nginx/access.log \
    && touch /var/log/nginx/error.log

# Comando de inicio
CMD ["/usr/bin/supervisord", "-c", "/etc/supervisor/conf.d/supervisord.conf"]
