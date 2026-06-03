FROM php:8.5-fpm

RUN apt-get update && apt-get install -y \
    git curl unzip zip wget \
    libzip-dev libpng-dev libonig-dev libxml2-dev \
    libaio1t64 \
    && if [ -e /usr/lib/x86_64-linux-gnu/libaio.so.1t64 ] && [ ! -e /usr/lib/x86_64-linux-gnu/libaio.so.1 ]; then ln -s /usr/lib/x86_64-linux-gnu/libaio.so.1t64 /usr/lib/x86_64-linux-gnu/libaio.so.1; fi \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

ENV ORACLE_HOME=/opt/oracle/instantclient_21_12
ENV LD_LIBRARY_PATH=/opt/oracle/instantclient_21_12

RUN mkdir -p /opt/oracle && \
    wget -q "https://download.oracle.com/otn_software/linux/instantclient/2112000/instantclient-basiclite-linux.x64-21.12.0.0.0dbru.zip" \
         -O /tmp/ic-basic.zip && \
    wget -q "https://download.oracle.com/otn_software/linux/instantclient/2112000/instantclient-sdk-linux.x64-21.12.0.0.0dbru.zip" \
         -O /tmp/ic-sdk.zip && \
    unzip -oq /tmp/ic-basic.zip -d /opt/oracle && \
    unzip -oq /tmp/ic-sdk.zip -d /opt/oracle && \
    rm /tmp/ic-basic.zip /tmp/ic-sdk.zip && \
    echo /opt/oracle/instantclient_21_12 > /etc/ld.so.conf.d/oracle.conf && \
    ldconfig

RUN echo "instantclient,/opt/oracle/instantclient_21_12" | pecl install oci8-3.4.0 && \
    docker-php-ext-enable oci8 && \
    docker-php-ext-install mbstring bcmath exif pcntl gd zip

COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

COPY docker/php/conf.d/performance.ini /usr/local/etc/php/conf.d/99-performance.ini
COPY docker/php-fpm/zz-www.conf /usr/local/etc/php-fpm.d/zz-www.conf

WORKDIR /var/www/html
