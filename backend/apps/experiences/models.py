"""
Models for Experiences app
"""
from django.db import models
from django.utils.translation import gettext_lazy as _
from django.core.validators import MinValueValidator, MaxValueValidator
from common.mixins import UUIDModelMixin, TimeStampedModelMixin
from apps.routes.models import Ruta
from apps.users.models import User


class Experiencia(UUIDModelMixin, TimeStampedModelMixin):
    """Experience model"""

    turista = models.ForeignKey(
        User,
        on_delete=models.CASCADE,
        related_name="experiencias",
        verbose_name=_("turista"),
    )
    ruta = models.ForeignKey(
        Ruta,
        on_delete=models.CASCADE,
        related_name="experiencias",
        verbose_name=_("ruta"),
    )
    texto_experiencia = models.TextField(_("texto de experiencia"))
    calificacion = models.IntegerField(
        _("calificación"),
        validators=[MinValueValidator(1), MaxValueValidator(5)],
        help_text="Rating from 1 to 5",
    )
    latitud = models.DecimalField(_("latitud"), max_digits=9, decimal_places=6)
    longitud = models.DecimalField(_("longitud"), max_digits=9, decimal_places=6)
    fecha_creacion_local = models.DateTimeField(
        _("fecha creación local"), null=True, blank=True
    )

    class Meta:
        verbose_name = _("Experiencia")
        verbose_name_plural = _("Experiencias")
        ordering = ["-created_at"]

    def __str__(self):
        return f"Experiencia - {self.ruta.nombre} ({self.calificacion}⭐)"


class ImagenExperiencia(UUIDModelMixin, TimeStampedModelMixin):
    """Experience image model"""

    experiencia = models.ForeignKey(
        Experiencia,
        on_delete=models.CASCADE,
        related_name="imagenes",
        verbose_name=_("experiencia"),
    )
    imagen_url = models.URLField(_("imagen URL"), max_length=500)

    class Meta:
        verbose_name = _("Imagen de Experiencia")
        verbose_name_plural = _("Imágenes de Experiencia")
        ordering = ["created_at"]

    def __str__(self):
        return f"Imagen - {self.experiencia}"

