from django.utils.text import slugify
from django.core.files.storage import default_storage
import os
import uuid


def generate_unique_slug(model_class, title_field, instance=None):
    """
    Generate a unique slug for a model instance
    """
    base_slug = slugify(title_field)
    unique_slug = base_slug
    num = 1

    ModelClass = model_class
    while (
        ModelClass.objects.filter(slug=unique_slug)
        .exclude(id=instance.id if instance else None)
        .exists()
    ):
        unique_slug = f"{base_slug}-{num}"
        num += 1

    return unique_slug


def upload_to_path(instance, filename, folder="uploads"):
    """
    Generate upload path for files
    Example: uploads/2024/01/15/uuid-filename.ext
    """
    from datetime import datetime

    ext = filename.split(".")[-1]
    unique_filename = f"{uuid.uuid4()}-{filename}"
    date_path = datetime.now().strftime("%Y/%m/%d")

    return os.path.join(folder, date_path, unique_filename)


def delete_file(file_path):
    """
    Delete a file from storage
    """
    if file_path and default_storage.exists(file_path):
        default_storage.delete(file_path)


def get_client_ip(request):
    """
    Get client IP address from request
    """
    x_forwarded_for = request.META.get("HTTP_X_FORWARDED_FOR")
    if x_forwarded_for:
        ip = x_forwarded_for.split(",")[0]
    else:
        ip = request.META.get("REMOTE_ADDR")
    return ip


def format_phone_number(phone):
    """
    Format phone number to international format
    """
    import re

    # Remove all non-numeric characters
    phone = re.sub(r"\D", "", phone)

    # Add + if not present
    if not phone.startswith("+"):
        phone = "+" + phone

    return phone
