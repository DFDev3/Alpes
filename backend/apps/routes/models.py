"""
Models for Routes app
"""
from django.db import models
from django.utils.translation import gettext_lazy as _
from common.mixins import UUIDModelMixin, TimeStampedModelMixin


class Dificultad(models.TextChoices):
    """Difficulty levels for routes"""
    FACIL = "FACIL", _("Fácil")
    MODERADA = "MODERADA", _("Moderada")
    DIFICIL = "DIFICIL", _("Difícil")


class Ruta(UUIDModelMixin, TimeStampedModelMixin):
    """Route model"""

    orden = models.IntegerField(
        _("orden"),
        default=0,
        help_text="Order for display in lists (lower numbers first)",
    )
    nombre_i18n = models.JSONField(
        _("nombre i18n"), default=dict, help_text="JSON with es, en, fr translations"
    )
    descripcion_i18n = models.JSONField(
        _("descripcion i18n"),
        default=dict,
        help_text="JSON with es, en, fr translations",
    )
    municipio_origen = models.CharField(
        _("municipio origen"),
        max_length=100,
        blank=True,
        default="",
        help_text="Origin municipality/town",
    )
    municipio_destino = models.CharField(
        _("municipio destino"),
        max_length=100,
        blank=True,
        default="",
        help_text="Destination municipality/town",
    )
    distancia_km = models.FloatField(_("distancia en km"))
    duracion_horas = models.FloatField(_("duración en horas"))
    dificultad_i18n = models.JSONField(
        _("dificultad i18n"),
        default=dict,
        help_text="JSON with es, en, fr translations for difficulty level",
    )
    geofence_polygon = models.JSONField(
        _("geofence polygon"),
        null=True,
        blank=True,
        help_text="GeoJSON polygon for route geofence",
    )
    trail_coordinates = models.JSONField(
        _("trail coordinates"),
        null=True,
        blank=True,
        help_text="Array of [lat, lng] coordinates for the trail path",
    )
    kmz_file = models.FileField(
        _("KMZ file"),
        upload_to="rutas/kmz/",
        null=True,
        blank=True,
        help_text="KMZ file containing trail coordinates",
    )

    class Meta:
        verbose_name = _("Ruta")
        verbose_name_plural = _("Rutas")
        ordering = ["orden", "created_at"]

    def __str__(self):
        nombre_es = self.nombre_i18n.get("es", "Sin nombre")
        return f"{nombre_es}"

    @property
    def nombre(self):
        """Get name in Spanish"""
        return self.nombre_i18n.get("es", "")

    def get_nombre(self, lang="es"):
        """Get name in specified language"""
        return self.nombre_i18n.get(lang, self.nombre_i18n.get("es", ""))


class ImagenRuta(UUIDModelMixin, TimeStampedModelMixin):
    """Route image model"""

    ruta = models.ForeignKey(
        Ruta, on_delete=models.CASCADE, related_name="imagenes", verbose_name=_("ruta")
    )
    imagen_url = models.URLField(_("imagen URL"), max_length=500)
    orden = models.IntegerField(_("orden"), default=0, help_text="Order for gallery")

    class Meta:
        verbose_name = _("Imagen de Ruta")
        verbose_name_plural = _("Imágenes de Ruta")
        ordering = ["orden", "created_at"]

    def __str__(self):
        return f"Imagen {self.orden} - {self.ruta.nombre}"

