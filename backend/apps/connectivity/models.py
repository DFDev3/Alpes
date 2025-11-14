"""
Models for Connectivity app
"""
from django.db import models
from django.utils.translation import gettext_lazy as _
from common.mixins import UUIDModelMixin, TimeStampedModelMixin
from apps.routes.models import Ruta


class Operador(models.TextChoices):
    """Mobile operators"""
    CLARO = "CLARO", _("Claro")
    MOVISTAR = "MOVISTAR", _("Movistar")
    TIGO = "TIGO", _("Tigo")
    WOM = "WOM", _("WOM")


class Tecnologia(models.TextChoices):
    """Mobile technologies"""
    T3G = "3G", _("3G")
    T4G = "4G", _("4G")
    T5G = "5G", _("5G")


class DatoConectividadOficial(UUIDModelMixin, TimeStampedModelMixin):
    """Official connectivity data model"""

    ruta = models.ForeignKey(
        Ruta,
        on_delete=models.CASCADE,
        related_name="conectividad",
        verbose_name=_("ruta"),
    )
    latitud = models.DecimalField(_("latitud"), max_digits=9, decimal_places=6)
    longitud = models.DecimalField(_("longitud"), max_digits=9, decimal_places=6)
    operador = models.CharField(_("operador"), max_length=20, choices=Operador.choices)
    nivel_senal = models.IntegerField(
        _("nivel de señal"), help_text="Signal level 1-5 or dBm"
    )
    tecnologia = models.CharField(
        _("tecnología"), max_length=10, choices=Tecnologia.choices
    )

    class Meta:
        verbose_name = _("Dato de Conectividad Oficial")
        verbose_name_plural = _("Datos de Conectividad Oficial")
        ordering = ["-created_at"]

    def __str__(self):
        return f"{self.get_operador_display()} {self.get_tecnologia_display()} - {self.ruta.nombre}"

