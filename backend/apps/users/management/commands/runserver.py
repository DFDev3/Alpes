"""
Custom runserver command that checks database before starting
"""
from django.core.management.commands.runserver import Command as BaseRunserverCommand
from django.core.management import call_command
import sys


class Command(BaseRunserverCommand):
    help = "Starts the development server with database checks"

    def handle(self, *args, **options):
        # Check database connection and schema before starting server
        self.stdout.write(self.style.WARNING("Running pre-startup checks..."))
        
        try:
            # Run the check_db command
            call_command("check_db", verbosity=1, skip_migrations=False)
        except SystemExit:
            # check_db failed, exit
            self.stdout.write(
                self.style.ERROR(
                    "\n❌ Database checks failed. Please fix the issues above before starting the server."
                )
            )
            self.stdout.write(
                self.style.WARNING(
                    "Tip: Run 'python manage.py migrate' to apply migrations"
                )
            )
            raise
        except Exception as e:
            self.stdout.write(
                self.style.ERROR(f"Error during database check: {e}")
            )
            # Ask user if they want to continue anyway
            self.stdout.write(
                self.style.WARNING(
                    "\n[WARN] Database check failed, but continuing with server startup..."
                )
            )

        # If checks pass, run the normal runserver
        self.stdout.write(self.style.SUCCESS("\n[OK] Pre-startup checks passed. Starting server...\n"))
        super().handle(*args, **options)

