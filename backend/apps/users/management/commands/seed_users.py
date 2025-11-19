"""
Django management command to seed initial users data.
Usage: python manage.py seed_users
"""

from django.core.management.base import BaseCommand  # type: ignore
from django.utils import timezone # type: ignore
from django.contrib.auth import get_user_model # type: ignore


class Command(BaseCommand):
    help = "Seed initial users into the database"

    def handle(self, *args, **options):
        User = get_user_model()

        self.stdout.write(self.style.SUCCESS("\n" + "=" * 50))
        self.stdout.write(self.style.SUCCESS("   SEEDING USERS"))
        self.stdout.write(self.style.SUCCESS("=" * 50 + "\n"))

        users_data = [
            {
                "email": "admin@example.com",
                "password": "admin123",  # will be hashed
                "first_name": "Super",
                "last_name": "Admin",
                "phone": "+57 300 000 0000",
                "avatar": "avatars/avatar_cropped.png",
                "is_active": True,
                "is_staff": True,
                "is_superuser": True,
                "role": getattr(User, 'Role', None).SUPER_ADMIN if hasattr(User, 'Role') else 'SUPER_ADMIN',
                "consentimiento_informado": True,
            },
            {
                "email": "maria.turista@example.com",
                "password": "user12345",
                "first_name": "María",
                "last_name": "Turista",
                "phone": "+57 301 111 2233",
                "avatar": "avatars/maria.jpg",
                "is_active": True,
                "is_staff": False,
                "is_superuser": False,
                "role": getattr(User, 'Role', None).TURISTA if hasattr(User, 'Role') else 'TURISTA',
                "consentimiento_informado": True,
            },
            {
                "email": "juan.guia@example.com",
                "password": "user12345",
                "first_name": "Juan",
                "last_name": "Guía",
                "phone": "+57 302 555 6677",
                "avatar": "avatars/juan.jpg",
                "is_active": True,
                "is_staff": True,
                "is_superuser": False,
                "role": getattr(User, 'Role', None).ADMIN_LOCAL if hasattr(User, 'Role') else 'ADMIN_LOCAL',
                "consentimiento_informado": True,
            },
        ]

        created_count = 0
        skipped_count = 0

        for data in users_data:
            # Work on a copy so we can safely pop fields
            payload = data.copy()
            email = payload.pop("email")

            if User.objects.filter(email=email).exists():
                self.stdout.write(self.style.WARNING(f"⚠️  User '{email}' already exists, skipping..."))
                skipped_count += 1
                continue

            try:
                password = payload.pop("password")

                # Create user via manager to ensure password hashing
                user = User.objects.create_user(
                    email=email,
                    password=password,
                    **{
                        k: v
                        for k, v in payload.items()
                        if k
                        not in {
                            "last_login",
                            "date_joined",
                            "created_at",
                            "updated_at",
                        }
                    },
                )

                # Optional timestamps (date_joined available on AbstractUser)
                if not getattr(user, "date_joined", None):
                    try:
                        user.date_joined = timezone.now()
                    except Exception:
                        pass
                user.save()

                self.stdout.write(self.style.SUCCESS(f"✓ Created user: {email}"))
                created_count += 1

            except Exception as e:
                self.stdout.write(self.style.ERROR(f"✗ Error creating user '{email}': {str(e)}"))

        self.stdout.write(self.style.SUCCESS("\n" + "=" * 50))
        self.stdout.write(self.style.SUCCESS(f"✓ Created: {created_count} | ⚠️  Skipped: {skipped_count}"))
        self.stdout.write(self.style.SUCCESS("=" * 50 + "\n"))

        self.stdout.write(
            self.style.WARNING(
                "🔐 Default passwords are for development only. Change them in production.\n"
                "📸 Optional: Place avatar images under backend/media/avatars/ (admin.jpg, maria.jpg, juan.jpg).\n"
            )
        )
