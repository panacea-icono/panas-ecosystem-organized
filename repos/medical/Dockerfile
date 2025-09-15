FROM wordpress:php8.2-apache

# Enable useful Apache modules
RUN a2enmod rewrite headers expires

# Install common PHP extensions needed by plugins/themes
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
      libpng-dev libjpeg62-turbo-dev libfreetype6-dev libzip4 unzip wget; \
    docker-php-ext-configure gd --with-freetype --with-jpeg; \
    docker-php-ext-install -j"$(nproc)" gd zip; \
    rm -rf /var/lib/apt/lists/*

# PHP configuration overrides
COPY .docker/php/uploads.ini /usr/local/etc/php/conf.d/uploads.ini

# Healthcheck: ensure Apache responds
HEALTHCHECK --interval=30s --timeout=5s --start-period=30s CMD wget -qO- http://127.0.0.1/ || exit 1

# Note: The full WordPress core is provided by the base image.
# We only bind-mount the local wp-content from docker-compose.

EXPOSE 80

CMD ["apache2-foreground"]
