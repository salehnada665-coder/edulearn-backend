# استخدام بيئة PHP الرسمية مع خادم Apache
FROM php:8.4-apache

# تثبيت متطلبات النظام وامتدادات قواعد البيانات اللازمة لـ Laravel
RUN apt-get update && apt-get install -y \
    libpng-dev \
    libonig-dev \
    libxml2-dev \
    libpq-dev \
    zip \
    unzip \
    git \
    curl \
    && docker-php-ext-install pdo pdo_mysql pdo_pgsql mbstring gd bcmath

# تفعيل موديل Rewrite في خادم Apache لدعم مسارات Laravel
RUN a2enmod rewrite

# ضبط مسار الموقع ليشير إلى مجلد public داخل Laravel
ENV APACHE_DOCUMENT_ROOT=/var/www/html/public
RUN sed -ri -e 's!/var/www/html!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/sites-available/*.conf
RUN sed -ri -e 's!/var/www/!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/apache2.conf /etc/apache2/conf-available/*.conf

# تثبيت Composer
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# نسخ ملفات المشروع إلى الحاوية
WORKDIR /var/www/html
COPY . .

# تثبيت الحزم للإنتاج بدون أدوات التطوير
RUN composer install --no-dev --optimize-autoloader

# إعطاء الصلاحيات لمجلدات التخزين والكاش
RUN chown -R www-data:www-data /var/www/html/storage /var/www/html/bootstrap/cache \
    && chmod -R 775 /var/www/html/storage /var/www/html/bootstrap/cache

# المنفذ الافتراضي
RUN chown -R www-data:www-data /var/www/html/database && chmod -R 775 /var/www/html/database
EXPOSE 80

# أمر تشغيل الخادم وتطبيق الجداول تلقائياً
CMD php artisan storage:link || true && \
    php artisan migrate --force && \
    php artisan db:seed --class=UserSeeder --force && \
    chown -R www-data:www-data database storage && chmod -R 777 database storage && apache2-foreground
