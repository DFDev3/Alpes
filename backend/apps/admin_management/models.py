"""
Models for Admin app
"""
from django.db import models
from django.utils.translation import gettext_lazy as _
from common.mixins import UUIDModelMixin, TimeStampedModelMixin
from apps.routes.models import Ruta
from apps.users.models import User


class AdminRutaPermiso(UUIDModelMixin, TimeStampedModelMixin):
    """Admin route permission model"""

    admin = models.ForeignKey(
        User,
        on_delete=models.CASCADE,
        related_name="permisos_rutas",
        verbose_name=_("administrador"),
        limit_choices_to={"role__in": [User.Role.SUPER_ADMIN, User.Role.ADMIN_LOCAL]},
    )
    ruta = models.ForeignKey(
        Ruta,
        on_delete=models.CASCADE,
        related_name="permisos_admins",
        verbose_name=_("ruta"),
    )

    class Meta:
        verbose_name = _("Permiso de Ruta")
        verbose_name_plural = _("Permisos de Rutas")
        unique_together = [["admin", "ruta"]]
        ordering = ["-created_at"]

    def __str__(self):
        return f"{self.admin.email} - {self.ruta.nombre}"


class AdminMunicipioPermiso(UUIDModelMixin, TimeStampedModelMixin):
    """Admin municipality permission model"""

    admin = models.ForeignKey(
        User,
        on_delete=models.CASCADE,
        related_name="permisos_municipios",
        verbose_name=_("administrador"),
        limit_choices_to={"role__in": [User.Role.SUPER_ADMIN, User.Role.ADMIN_LOCAL]},
    )
    municipio = models.CharField(
        _("municipio"),
        max_length=100,
        help_text="Municipality name that admin can manage",
    )

    class Meta:
        verbose_name = _("Permiso de Municipio")
        verbose_name_plural = _("Permisos de Municipios")
        unique_together = [["admin", "municipio"]]
        ordering = ["-created_at"]

    def __str__(self):
        return f"{self.admin.email} - {self.municipio}"

