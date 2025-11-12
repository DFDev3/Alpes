from django.db import models
from common.mixins import TimeStampedModelMixin, SoftDeleteModelMixin


class BaseModel(TimeStampedModelMixin, models.Model):
    """
    Base model with timestamps
    All models should inherit from this
    """

    class Meta:
        abstract = True


class SoftDeleteModel(TimeStampedModelMixin, SoftDeleteModelMixin, models.Model):
    """
    Base model with timestamps and soft delete
    """

    class Meta:
        abstract = True
