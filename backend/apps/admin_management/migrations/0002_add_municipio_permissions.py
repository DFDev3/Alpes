# Generated migration for adding admin municipality permissions

from django.db import migrations, models
import django.db.models.deletion


class Migration(migrations.Migration):

    dependencies = [
        ('admin_management', '0001_initial'),
        ('users', '0001_initial'),
    ]

    operations = [
        migrations.CreateModel(
            name='AdminMunicipioPermiso',
            fields=[
                ('id', models.UUIDField(default=None, editable=False, primary_key=True, serialize=False)),
                ('created_at', models.DateTimeField(auto_now_add=True, verbose_name='created at')),
                ('updated_at', models.DateTimeField(auto_now=True, verbose_name='updated at')),
                ('municipio', models.CharField(
                    help_text='Municipality name that admin can manage',
                    max_length=100,
                    verbose_name='municipio'
                )),
                ('admin', models.ForeignKey(
                    limit_choices_to={'role__in': ['SUPER_ADMIN', 'ADMIN_LOCAL']},
                    on_delete=django.db.models.deletion.CASCADE,
                    related_name='permisos_municipios',
                    to='users.user',
                    verbose_name='administrador'
                )),
            ],
            options={
                'verbose_name': 'Permiso de Municipio',
                'verbose_name_plural': 'Permisos de Municipios',
                'ordering': ['-created_at'],
                'unique_together': {('admin', 'municipio')},
            },
        ),
    ]
