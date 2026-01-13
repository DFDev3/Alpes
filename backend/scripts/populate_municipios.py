"""
Script to populate municipio_origen and municipio_destino fields from route names
"""
import os
import sys
import django

# Setup Django
sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'config.settings.development')
django.setup()

from apps.routes.models import Ruta


def extract_municipios_from_name(nombre_es):
    """Extract origin and destination municipios from Spanish route name"""
    # Format is usually "Camino [Origin] - [Destination]"
    if ' - ' not in nombre_es:
        return None, None
    
    # Remove "Camino " prefix if it exists
    clean_name = nombre_es.replace('Camino ', '').replace('camino ', '')
    
    # Split by ' - '
    parts = clean_name.split(' - ')
    if len(parts) >= 2:
        origen = parts[0].strip()
        destino = parts[1].strip()
        return origen, destino
    
    return None, None


def populate_municipios():
    """Populate municipio fields for all routes"""
    rutas = Ruta.objects.all()
    updated_count = 0
    
    for ruta in rutas:
        nombre_es = ruta.nombre_i18n.get('es', '')
        if not nombre_es:
            print(f"Skipping {ruta.id} - no Spanish name")
            continue
        
        origen, destino = extract_municipios_from_name(nombre_es)
        
        if origen and destino:
            ruta.municipio_origen = origen
            ruta.municipio_destino = destino
            ruta.save()
            updated_count += 1
            print(f"Updated: {nombre_es} -> {origen} to {destino}")
        else:
            print(f"Could not parse: {nombre_es}")
    
    print(f"\nTotal routes updated: {updated_count}")


if __name__ == '__main__':
    print("Populating municipio fields...\n")
    populate_municipios()
    print("\nDone!")
