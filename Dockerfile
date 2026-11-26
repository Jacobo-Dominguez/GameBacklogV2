FROM ubuntu:latest

# Instalamos los paquetes del sistema necesarios para Laravel
RUN apt-get update && \
    apt-get install -y \
    apache2 \
    php \
    libapache2-mod-php \
    php-cli \
    php-common \
    php-sqlite3 \
    php-mysql \
    php-pgsql \
    php-gd \
    php-zip \
    php-bcmath \
    php-mbstring \
    php-xml \
    php-curl \
    php-intl \
    unzip \
    zip \
    git \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Habilitamos mod_rewrite de Apache para las rutas de Laravel
RUN a2enmod rewrite
RUN a2enmod ssl

# Directorios y permisos para Apache
RUN mkdir -p /var/run/apache2 /var/lock/apache2 /var/log/apache2
RUN chown -R www-data:www-data /var/run/apache2 /var/lock/apache2 /var/log/apache2

# Establecemos el directorio de trabajo en el directorio web raíz
WORKDIR /var/www/html/

# Copiamos la aplicación Laravel al directorio de trabajo del contenedor
COPY ./app /var/www/html/

# Instalamos Composer
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

# Instalamos las dependencias de Composer
RUN composer install \
    --no-interaction \
    --prefer-dist \
    --optimize-autoloader

# Permisos Laravel
RUN chown -R www-data:www-data \
    /var/www/html/storage \
    /var/www/html/bootstrap/cache \
    /var/www/html/database && \
    chmod -R 775 \
    /var/www/html/storage \
    /var/www/html/bootstrap/cache \
    /var/www/html/database

# Establecemos la raíz web de Apache en el directorio public del proyecto
ENV APACHE_DOCUMENT_ROOT=/var/www/html/public
RUN sed -ri -e 's!/var/www/html!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/sites-available/*.conf
RUN sed -ri -e 's!/var/www/!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/apache2.conf /etc/apache2/conf-available/*.conf

COPY ./config/gamebacklog-ssl.conf /etc/apache2/sites-available/gamebacklog-ssl.conf
RUN a2dissite 000-default && a2ensite gamebacklog-ssl.conf

EXPOSE 80

CMD ["apachectl", "-D", "FOREGROUND"]
