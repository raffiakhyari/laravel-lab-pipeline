
# ==========================================
# Stage 1: PHP Base
# ==========================================
FROM php:8.3-fpm-bookworm AS php-base

RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    unzip \
    curl \
    libpq-dev \
    libzip-dev \
    libicu-dev \
    libpng-dev \
    libjpeg62-turbo-dev \
    libfreetype6-dev \
    libxml2-dev \
    && docker-php-ext-configure gd \
        --with-freetype \
        --with-jpeg \
    && docker-php-ext-install -j$(nproc) \
        pdo_pgsql \
        pgsql \
        bcmath \
        intl \
        gd \
        zip \
        pcntl \
        opcache \
    && pecl install redis \
    && docker-php-ext-enable redis \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

COPY docker/php/production.ini \
    /usr/local/etc/php/conf.d/production.ini

COPY docker/php-fpm/www.conf \
    /usr/local/etc/php-fpm.d/www.conf

WORKDIR /var/www/html

# ==========================================
# Stage 2: Composer Dependencies
# ==========================================
FROM php-base AS dependencies

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

COPY composer.json composer.lock ./

RUN composer install \
    --no-dev \
    --prefer-dist \
    --no-interaction \
    --no-progress \
    --no-scripts \
    --optimize-autoloader


# ==========================================
# Stage 3: Laravel Runtime
# ==========================================
FROM php-base AS runtime

WORKDIR /var/www/html

COPY --from=dependencies /var/www/html/vendor ./vendor

COPY . .

RUN php artisan package:discover --ansi \
    && mkdir -p \
        storage/framework/cache \
        storage/framework/sessions \
        storage/framework/views \
        storage/logs \
        bootstrap/cache \
    && chown -R www-data:www-data storage bootstrap/cache \
    && chmod -R ug+rwX storage bootstrap/cache

EXPOSE 9000

CMD ["php-fpm", "-F"]


# ==========================================
# Stage 4: Nginx
# ==========================================
FROM nginx:1.28-alpine AS nginx

WORKDIR /var/www/html

COPY --from=runtime /var/www/html/public ./public

COPY docker/nginx/default.conf \
    /etc/nginx/conf.d/default.conf

EXPOSE 80
