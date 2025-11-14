from django.core.validators import RegexValidator
from django.utils.translation import gettext_lazy as _


phone_regex = RegexValidator(
    regex=r"^\+?1?\d{9,15}$",
    message=_(
        "Phone number must be entered in the format: '+999999999'. Up to 15 digits allowed."
    ),
)


class PhoneNumberValidator:
    """
    Validator for international phone numbers
    """

    message = _("Enter a valid phone number.")

    def __call__(self, value):
        import re

        pattern = r"^\+?1?\d{9,15}$"
        if not re.match(pattern, value):
            from django.core.exceptions import ValidationError

            raise ValidationError(self.message, code="invalid_phone")


def validate_file_size(value, max_size_mb=5):
    """
    Validate file size
    Args:
        value: File field value
        max_size_mb: Maximum file size in MB
    """
    from django.core.exceptions import ValidationError

    filesize = value.size
    max_size_bytes = max_size_mb * 1024 * 1024

    if filesize > max_size_bytes:
        raise ValidationError(
            _(
                f"Maximum file size is {max_size_mb}MB. Current file size is {filesize / 1024 / 1024:.2f}MB"
            )
        )


def validate_image_extension(value):
    """
    Validate image file extension
    """
    from django.core.exceptions import ValidationError
    import os

    ext = os.path.splitext(value.name)[1]
    valid_extensions = [".jpg", ".jpeg", ".png", ".gif", ".webp"]

    if not ext.lower() in valid_extensions:
        raise ValidationError(
            _(
                f'Unsupported file extension. Allowed extensions: {", ".join(valid_extensions)}'
            )
        )
