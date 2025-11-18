"""
Unified Django management command to seed all initial data.
Usage: python manage.py seed_db [--app APP_NAME]
"""

from django.core.management.base import BaseCommand
from django.core.management import call_command


class Command(BaseCommand):
    help = "Seed initial data for all apps or a specific app"

    def add_arguments(self, parser):
        parser.add_argument(
            "--app",
            type=str,
            help="Seed only a specific app (e.g., routes, users)",
        )
        parser.add_argument(
            "--skip-existing",
            action="store_true",
            help="Skip seeding if data already exists",
        )

    def handle(self, *args, **options):
        self.stdout.write(self.style.SUCCESS("\n" + "=" * 50))
        self.stdout.write(self.style.SUCCESS("   SEEDING DATABASE"))
        self.stdout.write(self.style.SUCCESS("=" * 50 + "\n"))

        app_name = options.get("app")
        
        # Define all seeders
        seeders = {
            "routes": "seed_routes",
            "users": "seed_users",
        }
        # Add more seeders here as they are created:
        # "services": "seed_services",
        # "users": "seed_users",

        if app_name:
            # Seed only specific app
            if app_name not in seeders:
                self.stdout.write(
                    self.style.ERROR(
                        f"✗ Unknown app: {app_name}\n"
                        f"Available apps: {', '.join(seeders.keys())}"
                    )
                )
                return

            self._run_seeder(seeders[app_name], app_name)
        else:
            # Seed all apps
            self.stdout.write(
                self.style.WARNING("Seeding all apps...\n")
            )
            for app, command_name in seeders.items():
                self._run_seeder(command_name, app)

        self.stdout.write(self.style.SUCCESS("\n" + "=" * 50))
        self.stdout.write(self.style.SUCCESS("   SEEDING COMPLETED"))
        self.stdout.write(self.style.SUCCESS("=" * 50 + "\n"))

    def _run_seeder(self, command_name, app_name):
        """Run a specific seeder command"""
        try:
            self.stdout.write(
                self.style.WARNING(f"🌱 Seeding {app_name}...")
            )
            call_command(command_name, verbosity=0)
            self.stdout.write(
                self.style.SUCCESS(f"✓ {app_name.capitalize()} seeded successfully")
            )
        except Exception as e:
            self.stdout.write(
                self.style.ERROR(f"✗ Error seeding {app_name}: {str(e)}")
            )

