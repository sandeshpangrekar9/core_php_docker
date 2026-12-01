FROM php:8.4-cli

# Install system dependencies and PHP extensions
RUN apt-get update && apt-get install -y \
    git \
    unzip \
    libzip-dev \
    && docker-php-ext-install \
        pdo_mysql \
        mysqli \
        zip \
    && rm -rf /var/lib/apt/lists/*

# Install Composer
# COPY --from=composer:2 /usr/bin/composer /usr/local/bin/composer
COPY --from=composer:2 /usr/bin/composer /usr/local/bin/composer

# Set working directory
WORKDIR /app

# Copy application files
COPY . .

# Install dependencies if composer.json exists
RUN if [ -f composer.json ]; then composer install; fi

# Expose application port
# EXPOSE 8000 is the container port, not the host port.
# It tells that your application inside the Docker container is intended to listen on port 8000.
EXPOSE 8000

# Start PHP's built-in development server
CMD ["php", "-S", "0.0.0.0:8000", "-t", "."]
