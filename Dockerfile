FROM php:8.3-apache

# GD necesita configurarse explicitamente con cada formato: sin --with-jpeg/--with-webp
# solo soporta PNG y WordPress no puede generar miniaturas de fotos JPEG/WebP.
# El upgrade parchea los paquetes que ya trae la imagen base; confold conserva la
# configuracion de Apache que la imagen de PHP modifica (sin el, dpkg preguntaria y fallaria).
RUN apt-get update \
    && apt-get upgrade -y -o Dpkg::Options::=--force-confold \
    && apt-get install -y imagemagick libpng-dev zlib1g-dev libjpeg62-turbo-dev libwebp-dev libfreetype6-dev libavif-dev \
    && docker-php-ext-configure gd --with-jpeg --with-webp --with-freetype --with-avif \
    && docker-php-ext-install -j"$(nproc)" gd mysqli pdo_mysql \
    && php -r 'foreach (["JPEG Support","PNG Support","WebP Support","FreeType Support","AVIF Support"] as $k) { if (empty(gd_info()[$k])) { fwrite(STDERR, "GD sin $k\n"); exit(1); } }' \
    && rm -rf /var/lib/apt/lists/*

ENTRYPOINT ["docker-php-entrypoint"]

WORKDIR /var/www/html

EXPOSE 80

CMD ["apache2-foreground"]
