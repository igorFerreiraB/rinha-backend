FROM php:8.3-fpm-alpine

# Build deps com fallback se $PHPIZE_DEPS estiver vazio; instala redis, bcmath e habilita opcache
RUN set -eux; \
    apk add --no-cache --virtual .build-deps ${PHPIZE_DEPS:-autoconf g++ make}; \
    pecl install redis; \
    docker-php-ext-enable redis; \
    docker-php-ext-install -j$(nproc) bcmath; \
    docker-php-ext-enable opcache; \
    apk del .build-deps

# OpCache + ajustes leves de PHP
RUN { \
  echo 'opcache.enable=1'; \
  echo 'opcache.enable_cli=0'; \
  echo 'opcache.jit=1205'; \
  echo 'opcache.jit_buffer_size=32M'; \
  echo 'opcache.memory_consumption=64'; \
  echo 'opcache.interned_strings_buffer=8'; \
  echo 'memory_limit=64M'; \
  echo 'expose_php=0'; \
} > /usr/local/etc/php/conf.d/tune.ini

WORKDIR /var/www/html