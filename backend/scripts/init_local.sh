#!/bin/bash

# Unix/Linux/Mac initialization script for local Django development
# This script sets up the database and initializes the project

set -e

echo ""
echo "╔═════════════════════════════════════════╗"
echo "║    🗄️  DATABASE SETUP INITIALIZATION     ║"
echo "╚═════════════════════════════════════════╝"
echo ""

# Check if virtual environment is activated
if [ -z "$VIRTUAL_ENV" ]; then
    echo "✗ Virtual environment is not activated!"
    echo "Please activate your virtual environment first:"
    echo "  source venv/bin/activate"
    exit 1
fi

echo "✓ Virtual environment detected: $VIRTUAL_ENV"
echo ""

# Check if manage.py exists
if [ ! -f manage.py ]; then
    echo "✗ manage.py not found!"
    echo "Please run this script from the backend directory."
    exit 1
fi

echo "Step 1: Checking database connection..."
python manage.py setup_db 2>/dev/null || true
echo ""

echo "Step 2: Running database setup command..."
python manage.py setup_db --create-superuser

if [ $? -eq 0 ]; then
    echo ""
    echo "╔═════════════════════════════════════════╗"
    echo "║      ✓ SETUP COMPLETED SUCCESSFULLY      ║"
    echo "╚═════════════════════════════════════════╝"
    echo ""
    echo "📝 Next steps:"
    echo "   1. Start dev server: python manage.py runserver"
    echo "   2. Visit http://localhost:8000/admin"
    echo "   3. Login with admin@alpesandes.com / admin123"
    echo ""
else
    echo ""
    echo "✗ Setup failed! Check the errors above."
    exit 1
fi

