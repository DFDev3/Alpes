"""
Custom Django management command to setup the database.
- Checks if MySQL is available
- Creates the database if it doesn't exist
- Runs migrations
- Creates a superuser if needed
"""

import os
import sys
from django.core.management.base import BaseCommand, CommandError
from django.db import connection
from django.core.management import call_command
from django.contrib.auth import get_user_model


class Command(BaseCommand):
    help = "Setup database: check MySQL, create tables, and run migrations"

    def add_arguments(self, parser):
        parser.add_argument(
            "--create-superuser",
            action="store_true",
            help="Automatically create a superuser if it doesn't exist",
        )
        parser.add_argument(
            "--reset",
            action="store_true",
            help="Reset database (flush all data and re-run migrations)",
        )
        parser.add_argument(
            "--reset-migrations",
            action="store_true",
            help="Reset migrations (delete migration files and recreate from zero)",
        )
        parser.add_argument(
            "--seed",
            action="store_true",
            help="Run seeders after setup",
        )
        parser.add_argument(
            "--force",
            action="store_true",
            help="Skip confirmation prompts (use with --reset)",
        )

    def check_database_connection(self):
        """Check if database connection is available"""
        try:
            with connection.cursor() as cursor:
                cursor.execute("SELECT 1")
            self.stdout.write(
                self.style.SUCCESS("[+] Database connection successful")
            )
            return True
        except Exception as e:
            self.stdout.write(
                self.style.ERROR(f"[!] Database connection failed: {str(e)}")
            )
            return False

    def run_migrations(self):
        """Run all pending migrations"""
        try:
            self.stdout.write(self.style.WARNING("Running migrations..."))
            call_command("migrate", "--noinput", verbosity=0)
            self.stdout.write(
                self.style.SUCCESS("[+] Migrations completed successfully")
            )
            return True
        except Exception as e:
            self.stdout.write(
                self.style.ERROR(f"[!] Migration failed: {str(e)}")
            )
            return False

    def create_superuser(self):
        """Create a superuser if it doesn't exist"""
        User = get_user_model()
        email = os.environ.get("DJANGO_SUPERUSER_EMAIL", "admin@alpesandes.com")
        password = os.environ.get("DJANGO_SUPERUSER_PASSWORD", "admin123")

        try:
            if not User.objects.filter(email=email).exists():
                User.objects.create_superuser(email=email, password=password)
                self.stdout.write(
                    self.style.SUCCESS(
                        f"[+] Superuser '{email}' created successfully"
                    )
                )
            else:
                self.stdout.write(
                    self.style.WARNING(f"[*] Superuser '{email}' already exists")
                )
            return True
        except Exception as e:
            self.stdout.write(
                self.style.ERROR(f"[!] Failed to create superuser: {str(e)}")
            )
            return False

    def collect_static_files(self):
        """Collect static files"""
        try:
            self.stdout.write(self.style.WARNING("Collecting static files..."))
            call_command("collectstatic", "--noinput", verbosity=0)
            self.stdout.write(
                self.style.SUCCESS("[+] Static files collected successfully")
            )
            return True
        except Exception as e:
            self.stdout.write(
                self.style.WARNING(
                    f"[*] Static files collection skipped: {str(e)}"
                )
            )
            return True  # Don't fail on static files

    def flush_database(self, force=False):
        """Flush database (clear all data)"""
        try:
            if not force:
                if input(
                    self.style.WARNING(
                        "Are you sure you want to flush the database? (yes/no): "
                    )
                ).lower() != "yes":
                    self.stdout.write(self.style.ERROR("[!] Flush cancelled"))
                    return False

            self.stdout.write(self.style.WARNING("Flushing database..."))
            call_command("flush", "--noinput", verbosity=0)
            self.stdout.write(
                self.style.SUCCESS("[+] Database flushed successfully")
            )
            return True
        except Exception as e:
            self.stdout.write(self.style.ERROR(f"[!] Flush failed: {str(e)}"))
            return False

    def reset_migrations(self):
        """Reset migrations by deleting migration files and recreating"""
        import os
        from pathlib import Path
        
        self.stdout.write(self.style.WARNING("⚠️  Resetting migrations..."))
        self.stdout.write(
            self.style.WARNING(
                "This will delete all migration files except __init__.py"
            )
        )
        
        if input("Continue? (yes/no): ").lower() != "yes":
            self.stdout.write(self.style.ERROR("[!] Reset cancelled"))
            return False
        
        # Find all migration files
        apps_dir = Path(__file__).parent.parent.parent.parent.parent / "apps"
        migration_files = []
        
        for app_dir in apps_dir.iterdir():
            migrations_dir = app_dir / "migrations"
            if migrations_dir.exists():
                for migration_file in migrations_dir.glob("*.py"):
                    if migration_file.name != "__init__.py":
                        migration_files.append(migration_file)
        
        # Delete migration files
        for migration_file in migration_files:
            migration_file.unlink()
            self.stdout.write(
                self.style.WARNING(f"  Deleted: {migration_file}")
            )
        
        self.stdout.write(
            self.style.SUCCESS("[+] Migration files deleted")
        )
        self.stdout.write(
            self.style.WARNING(
                "Now run: python manage.py makemigrations"
            )
        )
        return True

    def run_seeders(self):
        """Run all seeders"""
        try:
            self.stdout.write(self.style.WARNING("Running seeders..."))
            call_command("seed_db", verbosity=1)
            self.stdout.write(
                self.style.SUCCESS("[+] Seeders completed successfully")
            )
            return True
        except Exception as e:
            self.stdout.write(
                self.style.WARNING(f"[*] Seeders skipped: {str(e)}")
            )
            return True  # Don't fail on seeders

    def handle(self, *args, **options):
        self.stdout.write(
            self.style.SUCCESS(
                "\n" + "=" * 41
            )
        )
        self.stdout.write(
            self.style.SUCCESS(
                "   DATABASE SETUP INITIALIZATION"
            )
        )
        self.stdout.write(
            self.style.SUCCESS(
                "=" * 41 + "\n"
            )
        )

        # Step 1: Check database connection
        if not self.check_database_connection():
            raise CommandError(
                "Cannot proceed without a working database connection. "
                "Please ensure MySQL is running and properly configured."
            )

        # Step 2: Reset migrations if requested
        if options["reset_migrations"]:
            if not self.reset_migrations():
                raise CommandError("Failed to reset migrations")
            # After resetting migrations, user needs to run makemigrations
            return

        # Step 3: Flush database if requested
        if options["reset"]:
            if not self.flush_database(force=options.get("force", False)):
                raise CommandError("Failed to flush database")

        # Step 4: Run migrations
        if not self.run_migrations():
            self.stdout.write(
                self.style.WARNING(
                    "Attempting migrations with --fake-initial..."
                )
            )
            try:
                call_command("migrate", "--noinput", "--fake-initial", verbosity=0)
                self.stdout.write(
                    self.style.SUCCESS(
                        "✓ Migrations completed with --fake-initial"
                    )
                )
            except Exception as e:
                raise CommandError(f"Migrations failed even with --fake-initial: {e}")

        # Step 5: Collect static files
        self.collect_static_files()

        # Step 6: Create superuser if requested
        if options["create_superuser"]:
            self.create_superuser()

        # Step 7: Run seeders if requested
        if options.get("seed"):
            self.run_seeders()

        self.stdout.write(
            self.style.SUCCESS(
                "\n" + "=" * 41
            )
        )
        self.stdout.write(
            self.style.SUCCESS("   SETUP COMPLETED SUCCESSFULLY")
        )
        self.stdout.write(
            self.style.SUCCESS(
                "=" * 41 + "\n"
            )
        )
        self.stdout.write(
            self.style.WARNING(
                "Next steps:\n"
                "   1. Start dev server: python manage.py runserver\n"
                "   2. Visit http://localhost:8000/admin\n"
            )
        )

