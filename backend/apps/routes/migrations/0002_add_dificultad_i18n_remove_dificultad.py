from django.db import migrations, models


def backfill_dificultad_i18n(apps, schema_editor):
    Ruta = apps.get_model('routes', 'Ruta')
    mapping = {
        'FACIL': {"es": "Fácil", "en": "Easy", "fr": "Facile"},
        'MODERADA': {"es": "Moderada", "en": "Moderate", "fr": "Modéré"},
        'DIFICIL': {"es": "Difícil", "en": "Hard", "fr": "Difficile"},
    }
    for r in Ruta.objects.all():
        try:
            current = getattr(r, 'dificultad_i18n', None)
        except Exception:
            current = None
        if not current:
            code = getattr(r, 'dificultad', None)
            r.dificultad_i18n = mapping.get(code, {})
            try:
                r.save(update_fields=['dificultad_i18n'])
            except Exception:
                # Fallback if DB backend doesn't support update_fields cleanly here
                r.save()


class Migration(migrations.Migration):
    dependencies = [
        ('routes', '0001_initial'),
    ]

    operations = [
        migrations.AddField(
            model_name='ruta',
            name='dificultad_i18n',
            field=models.JSONField(default=dict, help_text='JSON with es, en, fr translations for difficulty level', verbose_name='dificultad i18n'),
        ),
        migrations.RunPython(backfill_dificultad_i18n, migrations.RunPython.noop),
        migrations.RemoveField(
            model_name='ruta',
            name='dificultad',
        ),
    ]
