# syntax=docker/dockerfile:1

FROM php:8.3-fpm-trixie
RUN apt-get update \
    && apt-get install --yes --no-install-recommends curl nginx supervisor \
    && rm -rf /var/lib/apt/lists/* \
    && docker-php-ext-enable opcache \
    && cp "$PHP_INI_DIR/php.ini-production" "$PHP_INI_DIR/php.ini"
COPY php-fpm.conf /usr/local/etc/php-fpm.conf
COPY docker/nginx.conf /etc/nginx/nginx.conf
COPY docker/supervisord.conf /etc/supervisord.conf
WORKDIR /app
COPY index.php favicon.ico /app/dist/
EXPOSE 80
HEALTHCHECK --interval=30s --timeout=5s --start-period=30s --retries=3 \
    CMD curl --fail --silent --show-error --output /dev/null http://localhost/ || exit 1
CMD ["supervisord", "--configuration", "/etc/supervisord.conf"]
