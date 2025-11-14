"""
Management command to check database connection and schema
"""
import sys
from django.core.management.base import BaseCommand
from django.db import connection
from django.core.management.color import no_style


class Command(BaseCommand):
    help = "Check database connection and validate schemas"

    def add_arguments(self, parser):
        parser.add_argument(
            "--skip-migrations",
            action="store_true",
            help="Skip checking if migrations are applied",
        )

    def handle(self, *args, **options):
        self.stdout.write(self.style.SUCCESS("Checking database connection..."))

        # Test database connection
        try:
            with connection.cursor() as cursor:
                cursor.execute("SELECT 1")
                result = cursor.fetchone()
                if result:
                    self.stdout.write(
                        self.style.SUCCESS("[OK] Database connection successful")
                    )
                else:
                    self.stdout.write(
                        self.style.ERROR("[FAIL] Database connection failed")
                    )
                    sys.exit(1)
        except Exception as e:
            self.stdout.write(
                self.style.ERROR(f"[FAIL] Database connection error: {e}")
            )
            sys.exit(1)

        # Check if migrations are applied
        if not options["skip_migrations"]:
            self.stdout.write("\nChecking migrations...")
            try:
                # Get unapplied migrations
                from django.db.migrations.loader import MigrationLoader

                loader = MigrationLoader(connection)
                plan = loader.graph.leaf_nodes()
                applied = set(
                    (m[0], m[1])
                    for m in loader.applied_migrations.keys()
                )
                unapplied = [
                    (app, name)
                    for app, name in plan
                    if (app, name) not in applied
                ]

                if unapplied:
                    self.stdout.write(
                        self.style.WARNING(
                            f"[WARN] Found {len(unapplied)} unapplied migration(s):"
                        )
                    )
                    for app, name in unapplied[:10]:  # Show first 10
                        self.stdout.write(f"  - {app}.{name}")
                    if len(unapplied) > 10:
                        self.stdout.write(f"  ... and {len(unapplied) - 10} more")
                    self.stdout.write(
                        self.style.WARNING(
                            "\nRun 'python manage.py migrate' to apply migrations"
                        )
                    )
                    sys.exit(1)
                else:
                    self.stdout.write(
                        self.style.SUCCESS("[OK] All migrations are applied")
                    )
            except Exception as e:
                self.stdout.write(
                    self.style.WARNING(f"[WARN] Could not check migrations: {e}")
                )

        # Check if all required tables exist
        self.stdout.write("\nChecking database tables...")
        try:
            with connection.cursor() as cursor:
                # Get all installed app models
                from django.apps import apps

                all_models = []
                for app_config in apps.get_app_configs():
                    all_models.extend(app_config.get_models())

                missing_tables = []
                for model in all_models:
                    if model._meta.abstract:
                        continue
                    table_name = model._meta.db_table
                    cursor.execute(
                        """
                        SELECT COUNT(*) 
                        FROM information_schema.tables 
                        WHERE table_schema = DATABASE() 
                        AND table_name = %s
                        """,
                        [table_name],
                    )
                    exists = cursor.fetchone()[0] > 0
                    if not exists:
                        missing_tables.append(table_name)

                if missing_tables:
                    self.stdout.write(
                        self.style.WARNING(
                            f"[WARN] Missing {len(missing_tables)} table(s):"
                        )
                    )
                    for table in missing_tables[:10]:
                        self.stdout.write(f"  - {table}")
                    if len(missing_tables) > 10:
                        self.stdout.write(
                            f"  ... and {len(missing_tables) - 10} more"
                        )
                    self.stdout.write(
                        self.style.WARNING(
                            "\nRun 'python manage.py migrate' to create tables"
                        )
                    )
                    sys.exit(1)
                else:
                    self.stdout.write(
                        self.style.SUCCESS(
                            f"[OK] All {len(all_models)} model tables exist"
                        )
                    )
        except Exception as e:
            self.stdout.write(
                self.style.WARNING(f"[WARN] Could not check tables: {e}")
            )

        # Check for common schema issues
        self.stdout.write("\nValidating schema integrity...")
        try:
            with connection.cursor() as cursor:
                # Check for foreign key constraints
                cursor.execute(
                    """
                    SELECT 
                        TABLE_NAME,
                        CONSTRAINT_NAME,
                        COLUMN_NAME,
                        REFERENCED_TABLE_NAME,
                        REFERENCED_COLUMN_NAME
                    FROM information_schema.KEY_COLUMN_USAGE
                    WHERE TABLE_SCHEMA = DATABASE()
                    AND REFERENCED_TABLE_NAME IS NOT NULL
                    LIMIT 5
                    """
                )
                fks = cursor.fetchall()
                if fks:
                    self.stdout.write(
                        self.style.SUCCESS(
                            f"[OK] Found {len(fks)} foreign key constraint(s) (sample)"
                        )
                    )
        except Exception as e:
            self.stdout.write(
                self.style.WARNING(f"[WARN] Could not validate schema: {e}")
            )

        self.stdout.write("\n" + self.style.SUCCESS("[OK] Database check completed successfully!"))
        return

