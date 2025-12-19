# Generated migration for adding origin and destination municipalities

from django.db import migrations, models


class Migration(migrations.Migration):

    dependencies = [
        ('routes', '0006_alter_ruta_kmz_file'),
    ]

    operations = [
        migrations.AddField(
            model_name='ruta',
            name='municipio_origen',
            field=models.CharField(
                blank=True,
                default='',
                help_text='Origin municipality/town',
                max_length=100,
                verbose_name='municipio origen'
            ),
        ),
        migrations.AddField(
            model_name='ruta',
            name='municipio_destino',
            field=models.CharField(
                blank=True,
                default='',
                help_text='Destination municipality/town',
                max_length=100,
                verbose_name='municipio destino'
            ),
        ),
    ]
