FROM ubuntu:24.04

RUN apt-get update \
    && apt-get install -y --no-install-recommends apache2 \
    && rm -rf /var/lib/apt/lists/* \
    && printf 'ServerName localhost\n' > /etc/apache2/conf-available/server-name.conf \
    && a2enconf server-name

COPY index.html site.css cards.js cards.json localization.js localization.csv /var/www/html/
COPY assets/ /var/www/html/assets/
COPY vendor/ /var/www/html/vendor/

EXPOSE 80
CMD ["/bin/sh", "-c", ". /etc/apache2/envvars && install -d -m 0755 \"$APACHE_RUN_DIR\" && install -d -m 0755 -o \"$APACHE_RUN_USER\" -g \"$APACHE_RUN_GROUP\" \"$APACHE_LOCK_DIR\" && exec /usr/sbin/apache2 -D FOREGROUND"]
