"""
Models for Services app
"""
from django.db import models
from django.utils.translation import gettext_lazy as _
from common.mixins import UUIDModelMixin, TimeStampedModelMixin
from apps.routes.models import Ruta


class TipoServicio(models.TextChoices):
    """Service types"""
    POLICIA = "POLICIA", _("Policía")
    HOSPITAL = "HOSPITAL", _("Hospital")
    BOMBEROS = "BOMBEROS", _("Bomberos")
    RESTAURANTE = "RESTAURANTE", _("Restaurante")
    HOTEL = "HOTEL", _("Hotel")


class Servicio(UUIDModelMixin, TimeStampedModelMixin):
    """Service model"""

    ruta = models.ForeignKey(
        Ruta,
        on_delete=models.CASCADE,
        related_name="servicios",
        verbose_name=_("ruta"),
    )
    nombre_i18n = models.JSONField(
        _("nombre i18n"), default=dict, help_text="JSON with es, en, fr translations"
    )
    tipo_servicio = models.CharField(
        _("tipo de servicio"), max_length=20, choices=TipoServicio.choices
    )
    telefono = models.CharField(_("teléfono"), max_length=20, blank=True)
    enlace_web = models.URLField(_("enlace web"), max_length=500, blank=True)
    latitud = models.DecimalField(_("latitud"), max_digits=9, decimal_places=6)
    longitud = models.DecimalField(_("longitud"), max_digits=9, decimal_places=6)

    class Meta:
        verbose_name = _("Servicio")
        verbose_name_plural = _("Servicios")
        ordering = ["tipo_servicio", "created_at"]

    def __str__(self):
        nombre_es = self.nombre_i18n.get("es", "Sin nombre")
        return f"{nombre_es} ({self.get_tipo_servicio_display()})"

    def get_nombre(self, lang="es"):
        """Get name in specified language"""
        return self.nombre_i18n.get(lang, self.nombre_i18n.get("es", ""))

