# Web server image: PHP 8.3.1 + Apache with the mysqli extension
FROM php:8.3.1-apache

# Install the mysqli extension used by the application to talk to MySQL
RUN docker-php-ext-install mysqli && docker-php-ext-enable mysqli

# The login page sends a redirect header after HTML has been output,
# so enable output buffering to let the redirect work.
RUN echo "output_buffering = 4096" > /usr/local/etc/php/conf.d/app.ini

# Package the application code into the image
COPY index.php home.php /var/www/html/
COPY includes/ /var/www/html/includes/
COPY assets/ /var/www/html/assets/
RUN chown -R www-data:www-data /var/www/html

EXPOSE 80
