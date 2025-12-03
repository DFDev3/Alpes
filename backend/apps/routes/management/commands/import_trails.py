"""
Management command to import trail coordinates from KMZ file
"""
import zipfile
import xml.etree.ElementTree as ET
from django.core.management.base import BaseCommand
from apps.routes.models import Ruta


class Command(BaseCommand):
    help = "Import trail coordinates from KMZ file and assign to routes by orden"

    def add_arguments(self, parser):
        parser.add_argument(
            'kmz_path',
            type=str,
            help='Path to the KMZ file (e.g., mobile/assets/trails/Track_Senderos.kmz)'
        )

    def handle(self, *args, **options):
        kmz_path = options['kmz_path']
        
        self.stdout.write(self.style.SUCCESS(f"\n{'=' * 60}"))
        self.stdout.write(self.style.SUCCESS(f"Importing trails from: {kmz_path}"))
        self.stdout.write(self.style.SUCCESS(f"{'=' * 60}\n"))

        try:
            # Extract and parse KML from KMZ
            trails = self._extract_trails_from_kmz(kmz_path)
            
            if not trails:
                self.stdout.write(self.style.ERROR("❌ No trails found in KMZ file"))
                return
            
            self.stdout.write(self.style.SUCCESS(f"✓ Found {len(trails)} trails in KMZ\n"))
            
            # Get all routes ordered by orden
            routes = Ruta.objects.all().order_by('orden')
            
            if routes.count() == 0:
                self.stdout.write(self.style.ERROR("❌ No routes found in database. Run seed_routes first."))
                return
            
            # Assign trails to routes based on orden
            updated_count = 0
            for i, route in enumerate(routes):
                if i < len(trails):
                    route.trail_coordinates = trails[i]
                    route.save(update_fields=['trail_coordinates'])
                    
                    points_count = len(trails[i])
                    self.stdout.write(
                        self.style.SUCCESS(
                            f"✓ Route {route.orden}: {route.nombre} → {points_count} coordinates"
                        )
                    )
                    updated_count += 1
                else:
                    self.stdout.write(
                        self.style.WARNING(
                            f"⚠ Route {route.orden}: {route.nombre} → No trail available"
                        )
                    )
            
            self.stdout.write(self.style.SUCCESS(f"\n{'=' * 60}"))
            self.stdout.write(self.style.SUCCESS(f"✓ Updated {updated_count} routes with trail data"))
            self.stdout.write(self.style.SUCCESS(f"{'=' * 60}\n"))
            
        except FileNotFoundError:
            self.stdout.write(self.style.ERROR(f"❌ File not found: {kmz_path}"))
        except Exception as e:
            self.stdout.write(self.style.ERROR(f"❌ Error: {str(e)}"))
    
    def _extract_trails_from_kmz(self, kmz_path):
        """Extract trail coordinates from KMZ file"""
        trails = []
        
        with zipfile.ZipFile(kmz_path, 'r') as kmz:
            # Find the KML file inside the KMZ
            kml_files = [f for f in kmz.namelist() if f.endswith('.kml')]
            
            if not kml_files:
                raise ValueError("No KML file found in KMZ")
            
            # Parse the first KML file
            with kmz.open(kml_files[0]) as kml_file:
                tree = ET.parse(kml_file)
                root = tree.getroot()
                
                # Handle XML namespaces
                ns = {'kml': 'http://www.opengis.net/kml/2.2'}
                
                # Find all Placemarks
                for placemark in root.findall('.//kml:Placemark', ns):
                    # Look for LineString or MultiGeometry containing LineStrings
                    multi_geometry = placemark.find('.//kml:MultiGeometry', ns)
                    
                    if multi_geometry:
                        # Handle MultiGeometry - extract each LineString as separate trail
                        for linestring in multi_geometry.findall('.//kml:LineString', ns):
                            coords = self._parse_coordinates(linestring, ns)
                            if coords:
                                trails.append(coords)
                    else:
                        # Single LineString
                        linestring = placemark.find('.//kml:LineString', ns)
                        if linestring:
                            coords = self._parse_coordinates(linestring, ns)
                            if coords:
                                trails.append(coords)
        
        return trails
    
    def _parse_coordinates(self, linestring, ns):
        """Parse coordinates from LineString element"""
        coordinates_elem = linestring.find('kml:coordinates', ns)
        if coordinates_elem is None or not coordinates_elem.text:
            return []
        
        coords_text = coordinates_elem.text.strip()
        coordinates = []
        
        for coord_str in coords_text.split():
            parts = coord_str.strip().split(',')
            if len(parts) >= 2:
                try:
                    lng = float(parts[0])
                    lat = float(parts[1])
                    coordinates.append([lat, lng])
                except ValueError:
                    continue
        
        return coordinates
