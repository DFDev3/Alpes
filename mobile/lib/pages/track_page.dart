import 'dart:async';
import 'package:flutter/material.dart';
import '../models/ruta.dart';
import '../services/ruta_service.dart';

class TrackPage extends StatefulWidget {
  final String language;
  final Ruta ruta;
  final VoidCallback onBack;
  final VoidCallback onReportAlert;
  final VoidCallback onLeaveExperience;

  const TrackPage({
    required this.language,
    required this.ruta,
    required this.onBack,
    required this.onReportAlert,
    required this.onLeaveExperience,
    super.key,
  });

  @override
  State<TrackPage> createState() => _TrackPageState();
}

class _TrackPageState extends State<TrackPage> {
  Map<String, dynamic>? _detail;
  bool _loading = false;
  String? _error;
  final Map<String, double> _aspectCache = {};

  @override
  void initState() {
    super.initState();
    _fetchDetail();
  }

  Future<void> _fetchDetail() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final detail = await RutaService().fetchRutaDetail(widget.ruta.rutaId);
      setState(() {
        _detail = detail;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  String _routeName() {
    final lang = widget.language;
    final fromDetail = _detail?['nombre_i18n'];
    if (fromDetail is Map) {
      final v = fromDetail[lang] ?? fromDetail['es'] ?? fromDetail.values.first;
      if (v is String && v.isNotEmpty) return v;
    } else if (fromDetail is String && fromDetail.isNotEmpty) {
      return fromDetail;
    }
    return widget.ruta.nombre;
  }

  String _routeDescription() {
    final lang = widget.language;
    final fromDetail = _detail?['descripcion_i18n'];
    if (fromDetail is Map) {
      final v = fromDetail[lang] ?? fromDetail['es'] ?? fromDetail.values.first;
      if (v is String) return v;
    } else if (fromDetail is String) {
      return fromDetail;
    }
    return '';
  }

  // -----------------------------
  // Difficulty color helper
  // -----------------------------
  Color _difficultyColor() {
    final value = (_detail?['dificultad'] as String?) ?? widget.ruta.dificultad;
    final v = value.toLowerCase();
    if (v.contains('facil') || v.contains('easy')) return Colors.green;
    if (v.contains('moderad') || v.contains('moderate') || v.contains('medium')) return Colors.orange;
    if (v.contains('dificil') || v.contains('hard')) return Colors.red;
    return Colors.grey;
  }

  List<Map<String, dynamic>> _gallery() {
    final g = _detail?['galeria'];
    if (g is List) {
      return g.whereType<Map<String, dynamic>>().toList();
    }
    return const [];
  }

  String _imgUrl(String url) {
    if (url.startsWith('http://') || url.startsWith('https://')) return url;
    if (!url.startsWith('/')) return 'http://127.0.0.1:8000/$url';
    return 'http://127.0.0.1:8000$url';
  }

  // -----------------------------
  // UI
  // -----------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
          // HEADER
          Container(
            padding: const EdgeInsets.only(top: 50, left: 16, right: 16, bottom: 16),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: Colors.black12)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: widget.onBack,
                  child: Row(
                    children: [
                      const Icon(Icons.arrow_back, size: 22),
                      const SizedBox(width: 8),
                      const Text("Back"),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        _routeName(),
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: _difficultyColor().withOpacity(0.15),
                        border: Border.all(color: _difficultyColor()),
                      ),
                      child: Text(
                        ((_detail?['dificultad'] as String?) ?? widget.ruta.dificultad),
                        style: TextStyle(
                          color: _difficultyColor(),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  ],
                ),
                if (_loading)
                  const Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: LinearProgressIndicator(minHeight: 2),
                ),
                if (_error != null)
                  Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(_error!, style: const TextStyle(color: Colors.red)),
                ),
                if (_routeDescription().isNotEmpty)
                  Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    _routeDescription(),
                    style: const TextStyle(color: Colors.grey),
                  ),
                ),
              ],
            ),
          ),

          // MAP IMAGE (mapa.jpg)
          Padding(
            padding: const EdgeInsets.all(16),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: _imageWithAspect(_mapImageUrl(), label: 'Map'),
            ),
          ),

          // ELEVATION IMAGE (elevacion.jpg)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: _imageWithAspect(_elevationImageUrl(), label: 'Elevation'),
            ),
          ),

          // Removed: gallery thumbs

          // TRAIL STATS (distance, duration)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                const _StatBox(label: "Distance", valueLabel: "km"),
                const _StatBox(label: "Duration", valueLabel: "h"),
              ],
            ),
          ),

          // ACTION BUTTONS
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: widget.onReportAlert,
                    icon: const Icon(Icons.report),
                    label: const Text("Report Alert"),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: widget.onLeaveExperience,
                    icon: const Icon(Icons.star),
                    label: const Text("Leave Experience"),
                  ),
                ),
              ],
            ),
          ),
            ],
          ),
        ),
      ),
    );
  }
}

// ----------------------------------------------------
// SMALL HELPERS
// ----------------------------------------------------

class _StatBox extends StatelessWidget {
  final String label;
  final String valueLabel;

  const _StatBox({required this.label, required this.valueLabel});

  @override
  Widget build(BuildContext context) {
    final track = context.findAncestorStateOfType<_TrackPageState>();
    final distance = track?.widget.ruta.distanciaKm;
    final duration = track?.widget.ruta.duracionHoras;
    final value = label.toLowerCase().contains('distance')
        ? (distance != null ? '$distance $valueLabel' : '-')
        : (duration != null ? '$duration $valueLabel' : '-');
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      ],
    );
  }
}

extension _TrackImages on _TrackPageState {
  // Build a responsive image that preserves aspect ratio and shows entire image
  Widget _imageWithAspect(String? url, {required String label}) {
    if (url == null || url.isEmpty) {
      return Container(
        height: 220,
        width: double.infinity,
        color: Colors.grey[300],
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.image, size: 24),
            const SizedBox(width: 8),
            Text('$label not available'),
          ],
        ),
      );
    }
    return FutureBuilder<double>(
      future: _getAspectRatio(url),
      builder: (context, snapshot) {
        final ratio = snapshot.data;
        if (ratio == null) {
          // Loading or failed: show contained image with a reasonable height
          return SizedBox(
            height: 220,
            width: double.infinity,
            child: Image.network(url, fit: BoxFit.contain),
          );
        }
        return AspectRatio(
          aspectRatio: ratio,
          child: Image.network(url, fit: BoxFit.contain),
        );
      },
    );
  }

  // Derive base directory from any known image URL (galeria or portada)
  String? _baseDir() {
    String? anyUrl;
    final gal = _gallery();
    if (gal.isNotEmpty) {
      final url = (gal.first['imagen_url'] ?? '').toString();
      if (url.isNotEmpty) anyUrl = _imgUrl(url);
    }
    anyUrl ??= widget.ruta.imagenPortadaUrl.isNotEmpty ? _imgUrl(widget.ruta.imagenPortadaUrl) : null;
    if (anyUrl == null || anyUrl.isEmpty) return null;
    final lastSlash = anyUrl.lastIndexOf('/');
    if (lastSlash <= 0) return null;
    return anyUrl.substring(0, lastSlash); // drop filename
  }

  String? _mapImageUrl() {
    final base = _baseDir();
    if (base == null) return null;
    return '$base/mapa.jpg';
    }

  String? _elevationImageUrl() {
    final base = _baseDir();
    if (base == null) return null;
    return '$base/elevacion.jpg';
  }

  Future<double> _getAspectRatio(String url) async {
    if (_aspectCache.containsKey(url)) return _aspectCache[url]!;
    final completer = Completer<double>();
    final img = Image.network(url);
    final ImageStream stream = img.image.resolve(const ImageConfiguration());
    ImageStreamListener? listener;
    listener = ImageStreamListener((ImageInfo info, bool syncCall) {
      final width = info.image.width.toDouble();
      final height = info.image.height.toDouble();
      if (height > 0) {
        final ratio = width / height;
        _aspectCache[url] = ratio;
        completer.complete(ratio);
      } else {
        completer.complete(16 / 9);
      }
      stream.removeListener(listener!);
    }, onError: (error, stackTrace) {
      completer.complete(16 / 9);
      stream.removeListener(listener!);
    });
    stream.addListener(listener);
    return completer.future;
  }
}



// Removed translation placeholder; using plain strings for labels
