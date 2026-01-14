"""
Utility for parsing KMZ files and extracting trail coordinates
"""
import zipfile
import io
import xml.etree.ElementTree as ET
from typing import List, Tuple, Optional


class KmzParser:
    """Parser for KMZ files to extract trail coordinates"""

    def __init__(self, kmz_file):
        """
        Initialize parser with KMZ file

        Args:
            kmz_file: Django UploadedFile or file-like object
        """
        self.kmz_file = kmz_file

    def parse(self) -> List[List[float]]:
        """
        Parse KMZ file and extract trail coordinates

        Returns:
            List of [lat, lng] coordinate pairs
        """
        kml_content = self._extract_kml()
        coordinates = self._parse_kml(kml_content)
        return coordinates

    def _extract_kml(self) -> str:
        """Extract KML content from KMZ archive or read KML directly"""
        try:
            # Read file content
            self.kmz_file.seek(0)
            file_bytes = self.kmz_file.read()
            
            # Check if it's a KML file (starts with XML declaration or <kml>)
            try:
                file_text = file_bytes.decode('utf-8')
                if file_text.strip().startswith('<?xml') or '<kml' in file_text[:200]:
                    # It's a KML file, return directly
                    return file_text
            except UnicodeDecodeError:
                pass  # Not a text file, assume it's KMZ

            # KMZ is a ZIP archive
            with zipfile.ZipFile(io.BytesIO(file_bytes), 'r') as kmz:
                # Find KML file (usually doc.kml or *.kml)
                kml_files = [f for f in kmz.namelist() if f.endswith('.kml')]

                if not kml_files:
                    raise ValueError("No KML file found in KMZ archive")

                # Read the first KML file
                kml_content = kmz.read(kml_files[0]).decode('utf-8')
                return kml_content

        except zipfile.BadZipFile:
            raise ValueError("Invalid KMZ file format")
        except Exception as e:
            raise ValueError(f"Error extracting KML: {str(e)}")

    def _parse_kml(self, kml_content: str) -> List[List[float]]:
        """
        Parse KML content and extract coordinates

        Args:
            kml_content: KML XML content as string

        Returns:
            List of [lat, lng] coordinate pairs
        """
        try:
            # Parse XML
            root = ET.fromstring(kml_content)

            # Define KML namespace
            ns = {'kml': 'http://www.opengis.net/kml/2.2'}

            # Find all LineString and Polygon coordinates
            coordinates = []

            # Check for LineString (most common for trails)
            for linestring in root.findall('.//kml:LineString/kml:coordinates', ns):
                coords = self._parse_coordinates(linestring.text)
                coordinates.extend(coords)

            # Check for Polygon (geofences)
            for polygon in root.findall('.//kml:Polygon//kml:coordinates', ns):
                coords = self._parse_coordinates(polygon.text)
                coordinates.extend(coords)

            # Fallback: check without namespace (some KML files don't use namespace)
            if not coordinates:
                for elem in root.iter():
                    if elem.tag.endswith('coordinates') and elem.text:
                        coords = self._parse_coordinates(elem.text)
                        coordinates.extend(coords)

            if not coordinates:
                raise ValueError("No coordinate data found in KML file")

            return coordinates

        except ET.ParseError as e:
            raise ValueError(f"Invalid KML XML format: {str(e)}")
        except Exception as e:
            raise ValueError(f"Error parsing KML: {str(e)}")

    def _parse_coordinates(self, coord_text: str) -> List[List[float]]:
        """
        Parse coordinate text from KML

        KML format: lng,lat,alt lng,lat,alt ...
        Output format: [[lat, lng], [lat, lng], ...]

        Args:
            coord_text: Raw coordinate text from KML

        Returns:
            List of [lat, lng] pairs
        """
        coordinates = []
        coord_text = coord_text.strip()

        # Split by whitespace or newlines
        coord_pairs = coord_text.split()

        for pair in coord_pairs:
            pair = pair.strip()
            if not pair:
                continue

            # Split by comma
            parts = pair.split(',')
            if len(parts) >= 2:
                try:
                    lng = float(parts[0])
                    lat = float(parts[1])
                    # KML uses lng,lat but we want lat,lng
                    coordinates.append([lat, lng])
                except ValueError:
                    # Skip invalid coordinates
                    continue

        return coordinates


def parse_kmz_file(kmz_file) -> List[List[float]]:
    """
    Convenience function to parse KMZ file

    Args:
        kmz_file: Django UploadedFile or file-like object

    Returns:
        List of [lat, lng] coordinate pairs
    """
    parser = KmzParser(kmz_file)
    return parser.parse()
