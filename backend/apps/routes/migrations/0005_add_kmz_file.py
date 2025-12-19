# Generated migration for adding KMZ file support

from django.db import migrations, models


class Migration(migrations.Migration):

    dependencies = [
        ('routes', '0004_ruta_trail_coordinates'),
    ]

    operations = [
        migrations.AddField(
            model_name='ruta',
            name='kmz_file',
            field=models.FileField(
                blank=True,
                help_text='KMZ file containing trail coordinates',
                null=True,
                upload_to='rutas/kmz/',
                verbose_name='KMZ File'
            ),
        ),
    ]
