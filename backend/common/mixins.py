from django.db import models
from django.utils.translation import gettext_lazy as _


class TimeStampedModelMixin(models.Model):
    """
    Abstract model that provides created_at and updated_at fields
    """

    created_at = models.DateTimeField(_("created at"), auto_now_add=True)
    updated_at = models.DateTimeField(_("updated at"), auto_now=True)

    class Meta:
        abstract = True


class SoftDeleteModelMixin(models.Model):
    """
    Abstract model that provides soft delete functionality
    """

    is_deleted = models.BooleanField(_("is deleted"), default=False)
    deleted_at = models.DateTimeField(_("deleted at"), null=True, blank=True)

    class Meta:
        abstract = True

    def soft_delete(self):
        """Soft delete the object"""
        from django.utils import timezone

        self.is_deleted = True
        self.deleted_at = timezone.now()
        self.save()

    def restore(self):
        """Restore soft deleted object"""
        self.is_deleted = False
        self.deleted_at = None
        self.save()


class UUIDModelMixin(models.Model):
    """
    Abstract model that uses UUID as primary key
    """

    import uuid

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)

    class Meta:
        abstract = True
