# ==============================================================================
# Base stage: FrankenPHP + PHP 8.5 + Drupal 12 required extensions
# ==============================================================================
FROM dunglas/frankenphp:1-php8.5 AS base

RUN apt-get update && apt-get install -y --no-install-recommends \
    mariadb-client \
    && rm -rf /var/lib/apt/lists/*

# PHP extensions required/recommended for Drupal 12 (OPcache is built-in on PHP 8.5)
RUN install-php-extensions \
    apcu \
    bcmath \
    exif \
    gd \
    intl \
    pdo_mysql \
    zip

COPY docker/php/php.ini /usr/local/etc/php/conf.d/90-drupal.ini

WORKDIR /app

# ==============================================================================
# Dev stage: Composer, git/unzip, msmtp (for Mailpit), and Xdebug
# ==============================================================================
FROM base AS dev

RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    unzip \
    msmtp \
    && rm -rf /var/lib/apt/lists/*

RUN install-php-extensions xdebug

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer
COPY docker/php/php.dev.ini /usr/local/etc/php/conf.d/99-drupal-env.ini
COPY docker/php/xdebug.ini /usr/local/etc/php/conf.d/99-xdebug.ini

# ==============================================================================
# Prod / UAT stage: Baked codebase, no dev tools, production PHP/OPcache config
# ==============================================================================
FROM base AS prod

COPY docker/php/php.prod.ini /usr/local/etc/php/conf.d/99-drupal-env.ini
COPY docker/frankenphp/Caddyfile /etc/frankenphp/Caddyfile

# Install production Composer dependencies and scaffold Drupal core
COPY --from=composer:2 /usr/bin/composer /usr/local/bin/composer
COPY composer.json composer.lock ./
RUN apt-get update && apt-get install -y --no-install-recommends git unzip \
    && composer install --no-dev --optimize-autoloader --no-interaction --no-progress \
    && rm -f /usr/local/bin/composer \
    && apt-get purge -y --auto-remove git unzip \
    && rm -rf /var/lib/apt/lists/* /root/.composer

# Copy project code, config, and site settings
COPY config ./config
COPY web ./web

RUN mkdir -p /app/web/sites/default/files /app/private \
    && chown -R www-data:www-data /app/web/sites/default/files /app/private
