# Start with PHP 8.4 and the command-line tools needed to run the app.
FROM php:8.4-cli

# Update the package list and install tools plus PHP database and ZIP support.
RUN apt-get update && apt-get install -y \
    git \
    unzip \
    libzip-dev \
    && docker-php-ext-install \
        pdo_mysql \
        mysqli \
        zip \
    && rm -rf /var/lib/apt/lists/*

# Copy Composer from its official image so PHP dependencies can be installed.
COPY --from=composer:2 /usr/bin/composer /usr/local/bin/composer

# Make /app the default folder for commands inside the container.
WORKDIR /app

# Copy this project folder into the image.
COPY . .

# Install Composer packages only when a composer.json file is present.
RUN if [ -f composer.json ]; then composer install --no-interaction --prefer-dist; fi

# Document that the application listens on port 8000 inside the container.
EXPOSE 8000

# Start PHP's built-in web server for local development.
CMD ["php", "-S", "0.0.0.0:8000", "-t", "."]
