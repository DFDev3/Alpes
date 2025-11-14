# Activate venv (each time)
.\.venv\Scripts\Activate.ps1

# Start server
python manage.py runserver

# Create new app
python manage.py startapp myapp apps/

# Make migrations after code changes
python manage.py makemigrations
python manage.py migrate

# Django shell
python manage.py shell

# Run tests
pytest