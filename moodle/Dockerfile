FROM php:8.2-apache

ARG MOODLE_VERSION=v5.1.0

RUN apt-get update && apt-get install -y --no-install-recommends \
    libpng-dev \
    libjpeg-dev \
    libfreetype6-dev \
    libxml2-dev \
    libzip-dev \
    libicu-dev \
    libpq-dev \
    libldap2-dev \
    libxslt1-dev \
    libsodium-dev \
    unzip \
    git \
    cron \
    && docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install -j$(nproc) \
    gd \
    intl \
    pgsql \
    pdo_pgsql \
    opcache \
    soap \
    xml \
    zip \
    exif \
    sodium \
    && pecl install redis \
    && docker-php-ext-enable redis \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

RUN a2enmod rewrite

ENV APACHE_DOCUMENT_ROOT=/var/www/html/public
RUN sed -ri -e 's!/var/www/html!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/sites-available/*.conf
RUN sed -ri -e 's!/var/www/!${APACHE_DOCUMENT_ROOT}/!g' /etc/apache2/apache2.conf /etc/apache2/conf-available/*.conf

RUN mv "$PHP_INI_DIR/php.ini-production" "$PHP_INI_DIR/php.ini"
COPY php-custom.ini "$PHP_INI_DIR/conf.d/99-moodle.ini"

RUN git clone --branch ${MOODLE_VERSION} --depth 1 \
    https://github.com/moodle/moodle.git /var/www/html \
    && git clone --branch MOODLE_500_STABLE --depth 1 \
    https://github.com/microsoft/moodle-auth_oidc.git /var/www/html/public/auth/oidc \
    && chown -R www-data:www-data /var/www/html

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer
RUN cd /var/www/html && composer install --no-dev --classmap-authoritative --no-interaction

RUN mkdir -p /var/www/moodledata \
    && chown -R www-data:www-data /var/www/moodledata

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 80

ENTRYPOINT ["/entrypoint.sh"]
CMD ["apache2-foreground"]
