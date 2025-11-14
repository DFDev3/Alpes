#!/usr/bin/env python
"""
Cross-platform initialization script for local Django development.
Works on Windows, Mac, and Linux without needing bash or batch files.

Usage:
    python scripts/init_local.py
    python scripts/init_local.py --reset
    python scripts/init_local.py --create-superuser
"""

import os
import sys
import subprocess
from pathlib import Path


def print_header():
    """Print welcome header"""
    print("\n")
    print("=" * 41)
    print("   DATABASE SETUP INITIALIZATION")
    print("=" * 41)
    print()


def check_virtual_env():
    """Check if virtual environment is activated"""
    if not hasattr(sys, "real_prefix") and not (
        hasattr(sys, "base_prefix") and sys.base_prefix != sys.prefix
    ):
        print("[!] Virtual environment is not activated!")
        print("\nActivate virtual environment first:")
        print("  Windows:   venv\\Scripts\\activate")
        print("  Mac/Linux: source venv/bin/activate")
        return False

    venv_path = os.environ.get("VIRTUAL_ENV", "unknown")
    print(f"[+] Virtual environment detected: {venv_path}")
    return True


def check_manage_py():
    """Check if we're in the right directory"""
    if not Path("manage.py").exists():
        print(
            "[!] manage.py not found!\n"
            "Please run this script from the backend directory."
        )
        return False
    return True


def run_django_command(cmd, description):
    """Run a Django management command"""
    print(f"\n{description}...")
    try:
        result = subprocess.run(cmd, shell=True, capture_output=True, text=True)
        if result.returncode == 0:
            print(f"[+] {description} completed successfully")
            return True
        else:
            print(f"[!] {description} failed:")
            print(result.stderr)
            return False
    except Exception as e:
        print(f"[!] Error: {str(e)}")
        return False


def main():
    """Main setup function"""
    print_header()

    # Step 1: Check virtual environment
    if not check_virtual_env():
        sys.exit(1)

    # Step 2: Check manage.py
    if not check_manage_py():
        sys.exit(1)

    print("\n" + "=" * 41)
    print("Starting database setup...")
    print("=" * 41 + "\n")

    # Step 3: Run setup_db command
    args = " ".join(sys.argv[1:])  # Pass any command line arguments
    if not run_django_command(
        f"python manage.py setup_db {args}",
        "Database setup",
    ):
        print("\n[!] Setup failed!")
        sys.exit(1)

    # Print success message
    print("\n")
    print("=" * 41)
    print("   SETUP COMPLETED SUCCESSFULLY")
    print("=" * 41)
    print("\n")
    print("Next steps:")
    print("   1. Start dev server: python manage.py runserver")
    print("   2. Visit http://localhost:8000/admin")
    print("   3. Login with admin@alpesandes.com / admin123")
    print("\n")


if __name__ == "__main__":
    main()

