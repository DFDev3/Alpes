"""
Models for Alerts app
"""
from django.db import models
from django.utils.translation import gettext_lazy as _
from common.mixins import UUIDModelMixin, TimeStampedModelMixin
from apps.routes.models import Ruta
from apps.users.models import User


class TipoAlerta(models.TextChoices):
    """Alert types"""
    NATURAL_HAZARD = "NATURAL_HAZARD", _("Natural Hazard")
    OBSTACLE = "OBSTACLE", _("Obstacle")
    FALLEN_TREE = "FALLEN_TREE", _("Fallen Tree")
    PATH_NOT_CLEAR = "PATH_NOT_CLEAR", _("Path Not Clear")
    ANIMAL_HAZARD = "ANIMAL_HAZARD", _("Animal Hazard")
    LANDSLIDE = "LANDSLIDE", _("Landslide")
    FLOODING = "FLOODING", _("Flooding")
    BRIDGE_DAMAGED = "BRIDGE_DAMAGED", _("Bridge Damaged")
    SIGNAGE_MISSING = "SIGNAGE_MISSING", _("Signage Missing")
    OTHER = "OTHER", _("Other")


class EstadoAlerta(models.TextChoices):
    """Alert status"""
    NUEVA = "NUEVA", _("Nueva")
    EN_PROCESO = "EN_PROCESO", _("En Proceso")
    RESUELTA = "RESUELTA", _("Resuelta")


class Alerta(UUIDModelMixin, TimeStampedModelMixin):
    """Alert model"""

    turista = models.ForeignKey(
        User,
        on_delete=models.CASCADE,
        related_name="alertas",
        verbose_name=_("turista"),
    )
    ruta = models.ForeignKey(
        Ruta,
        on_delete=models.CASCADE,
        related_name="alertas",
        verbose_name=_("ruta"),
    )
    tipo_alerta = models.CharField(
        _("tipo de alerta"), max_length=20, choices=TipoAlerta.choices
    )
    descripcion_texto = models.TextField(_("descripción"))
    latitud = models.DecimalField(_("latitud"), max_digits=9, decimal_places=6)
    longitud = models.DecimalField(_("longitud"), max_digits=9, decimal_places=6)
    estado_alerta = models.CharField(
        _("estado de alerta"),
        max_length=20,
        choices=EstadoAlerta.choices,
        default=EstadoAlerta.NUEVA,
    )
    fecha_creacion_local = models.DateTimeField(
        _("fecha creación local"), null=True, blank=True
    )

    class Meta:
        verbose_name = _("Alerta")
        verbose_name_plural = _("Alertas")
        ordering = ["-created_at"]

    def __str__(self):
        return f"{self.get_tipo_alerta_display()} - {self.ruta.nombre}"


class ImagenAlerta(UUIDModelMixin, TimeStampedModelMixin):
    """Alert image model"""

    alerta = models.ForeignKey(
        Alerta,
        on_delete=models.CASCADE,
        related_name="imagenes",
        verbose_name=_("alerta"),
    )
    imagen_url = models.URLField(_("imagen URL"), max_length=500)

    class Meta:
        verbose_name = _("Imagen de Alerta")
        verbose_name_plural = _("Imágenes de Alerta")
        ordering = ["created_at"]

    def __str__(self):
        return f"Imagen - {self.alerta}"

