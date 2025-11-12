#!/bin/bash

# Exit on error
set -e

echo "Waiting for MySQL..."
while ! nc -z $DB_HOST $DB_PORT; do
  sleep 0.1
done
echo "MySQL started"

echo "Running migrations..."
python manage.py migrate --noinput || echo "Migration failed, attempting with --fake-initial..."
python manage.py migrate --noinput --fake-initial || echo "Migration with fake-initial failed, continuing anyway..."

echo "Collecting static files..."
python manage.py collectstatic --noinput || echo "Static files collection failed, continuing..."

echo "Creating superuser if not exists..."
python manage.py shell << END || echo "Superuser creation failed, continuing..."
from apps.users.models import User
import os

email = os.environ.get('DJANGO_SUPERUSER_EMAIL', 'admin@alpesandes.com')
password = os.environ.get('DJANGO_SUPERUSER_PASSWORD', 'admin123')

if not User.objects.filter(email=email).exists():
    User.objects.create_superuser(email=email, password=password)
    print(f'Superuser {email} created')
else:
    print(f'Superuser {email} already exists')
END

echo "Starting server..."
exec "$@"
