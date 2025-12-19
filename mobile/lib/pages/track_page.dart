import 'dart:async';
import 'package:flutter/material.dart';
import '../models/ruta.dart';
import '../services/ruta_service.dart';
import '../services/alert_service.dart';
import '../services/experience_service.dart';
import '../widgets/app_drawer.dart';

class TrackPage extends StatefulWidget {
  final String language;
  final Ruta ruta;
  final VoidCallback onBack;
  final Future<void> Function() onReportAlert;
  final Future<void> Function() onLeaveExperience;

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
  List<Map<String, dynamic>> _reports = [];
  List<Map<String, dynamic>> _reviews = [];
  bool _loadingReports = false;
  bool _loadingReviews = false;

  @override
  void initState() {
    super.initState();
    _fetchDetail();
    _fetchReportsAndReviews();
  }

  Future<void> _fetchReportsAndReviews() async {
    setState(() {
      _loadingReports = true;
      _loadingReviews = true;
    });

    try {
      final reports = await AlertService().fetchAlertsForRoute(widget.ruta.rutaId);
      setState(() {
        _reports = reports;
        _loadingReports = false;
      });
    } catch (e) {
      setState(() {
        _loadingReports = false;
      });
    }

    try {
      final reviews = await ExperienceService().fetchExperiencesForRoute(widget.ruta.rutaId);
      setState(() {
        _reviews = reviews;
        _loadingReviews = false;
      });
    } catch (e) {
      setState(() {
        _loadingReviews = false;
      });
    }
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
      drawer: const AppDrawer(),
      backgroundColor: Colors.grey[100],
      body: CustomScrollView(
        slivers: [
          // APP BAR with background image and gradient overlay
          SliverAppBar(
            expandedHeight: 120,
            floating: false,
            pinned: true,
            backgroundColor: Colors.green.shade700,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                _routeName(),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  shadows: [
                    Shadow(
                      offset: Offset(0, 1),
                      blurRadius: 3.0,
                      color: Color.fromARGB(160, 0, 0, 0),
                    ),
                  ],
                ),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // Background image
                  if (widget.ruta.imagenPortadaUrl.isNotEmpty)
                    Image.network(
                      _imgUrl(widget.ruta.imagenPortadaUrl),
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Colors.green.shade700, Colors.green.shade500],
                          ),
                        ),
                      ),
                    )
                  else
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Colors.green.shade700, Colors.green.shade500],
                        ),
                      ),
                    ),
                  // Dark gradient overlay for readability
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.5),
                          Colors.black.withValues(alpha: 0.7),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            leading: Builder(
              builder: (context) => Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.menu, color: Colors.white),
                    onPressed: () {
                      Scaffold.of(context).openDrawer();
                    },
                  ),
                ],
              ),
            ),
            actions: [
              IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.3),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.arrow_back, color: Colors.white),
                ),
                onPressed: widget.onBack,
              ),
            ],
          ),

          // CONTENT
          SliverList(
            delegate: SliverChildListDelegate([
              SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // HEADER CARD with difficulty and description
                    Container(
                      margin: const EdgeInsets.all(16),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  color: _difficultyColor().withValues(alpha: 0.15),
                                  border: Border.all(color: _difficultyColor(), width: 1.5),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(_difficultyIcon(), size: 18, color: _difficultyColor()),
                                    const SizedBox(width: 6),
                                    Text(
                                      ((_detail?['dificultad'] as String?) ?? widget.ruta.dificultad),
                                      style: TextStyle(
                                        color: _difficultyColor(),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Spacer(),
                              if (_loading)
                                SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation(Colors.green.shade700),
                                  ),
                                ),
                            ],
                          ),
                          if (_routeDescription().isNotEmpty) ...[
                            const SizedBox(height: 16),
                            Text(
                              _routeDescription(),
                              style: TextStyle(
                                color: Colors.grey.shade700,
                                fontSize: 15,
                                height: 1.5,
                              ),
                            ),
                          ],
                          if (_error != null) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.red.shade50,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.red.shade200),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.error_outline, color: Colors.red.shade700, size: 20),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _error!,
                                      style: TextStyle(color: Colors.red.shade700, fontSize: 13),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    // TRAIL STATS
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _StatCard(
                              icon: Icons.straighten,
                              label: "Distance",
                              value: '${widget.ruta.distanciaKm} km',
                              color: Colors.blue,
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 60,
                            color: Colors.grey.shade300,
                            margin: const EdgeInsets.symmetric(horizontal: 16),
                          ),
                          Expanded(
                            child: _StatCard(
                              icon: Icons.access_time,
                              label: "Duration",
                              value: '${widget.ruta.duracionHoras} h',
                              color: Colors.orange,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // ACTION BUTTONS - Prominent placement
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () async {
                                await widget.onReportAlert();
                                _fetchReportsAndReviews();
                              },
                              icon: const Icon(Icons.report_problem, size: 20),
                              label: const Text('Report Alert'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange.shade600,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 2,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () async {
                                await widget.onLeaveExperience();
                                _fetchReportsAndReviews();
                              },
                              icon: const Icon(Icons.rate_review, size: 20),
                              label: const Text('Leave Review'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green.shade600,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 2,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // MAP IMAGE
                    _buildImageSection(
                      title: 'Trail Map',
                      icon: Icons.map,
                      imageUrl: _mapImageUrl(),
                      emptyMessage: 'Map not available',
                    ),

                    const SizedBox(height: 16),

                    // ELEVATION IMAGE
                    _buildImageSection(
                      title: 'Elevation Profile',
                      icon: Icons.trending_up,
                      imageUrl: _elevationImageUrl(),
                      emptyMessage: 'Elevation profile not available',
                    ),

                    const SizedBox(height: 16),

                    // REPORTS SECTION
                    _buildReportsSection(),

                    const SizedBox(height: 16),

                    // REVIEWS SECTION
                    _buildReviewsSection(),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildImageSection({
    required String title,
    required IconData icon,
    required String? imageUrl,
    required String emptyMessage,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: Colors.green.shade700, size: 20),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          ClipRRect(
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(16),
              bottomRight: Radius.circular(16),
            ),
            child: _imageWithAspect(imageUrl, label: emptyMessage),
          ),
        ],
      ),
    );
  }

  IconData _difficultyIcon() {
    final value = (_detail?['dificultad'] as String?) ?? widget.ruta.dificultad;
    final v = value.toLowerCase();
    if (v.contains('facil') || v.contains('easy')) return Icons.check_circle;
    if (v.contains('moderad') || v.contains('moderate') || v.contains('medium')) return Icons.trending_up;
    if (v.contains('dificil') || v.contains('hard')) return Icons.warning;
    return Icons.info;
  }

  Widget _buildReportsSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.warning_amber, color: Colors.orange.shade700, size: 20),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Recent Reports',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_loadingReports)
              const Center(child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              ))
            else if (_reports.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'No reports yet',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ),
              )
            else ...[
              ..._reports.take(3).map((report) => _buildReportCard(report)),
              if (_reports.length > 3) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        '/reports_list',
                        arguments: {
                          'routeId': widget.ruta.rutaId,
                          'routeName': _routeName(),
                        },
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange.shade50,
                      foregroundColor: Colors.orange.shade700,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('See More Reports'),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildReportCard(Map<String, dynamic> report) {
    String formatAlertType(String? type) {
      if (type == null) return 'Unknown';
      return type.split('_').map((word) => 
        word[0].toUpperCase() + word.substring(1).toLowerCase()
      ).join(' ');
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.orange.shade700,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  formatAlertType(report['tipo_alerta']),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            report['descripcion_texto'] ?? 'No description',
            style: const TextStyle(fontSize: 14),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildReviewsSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.star, color: Colors.amber.shade700, size: 20),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Recent Reviews',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_loadingReviews)
              const Center(child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              ))
            else if (_reviews.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'No reviews yet',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ),
              )
            else ...[
              ..._reviews.take(3).map((review) => _buildReviewCard(review)),
              if (_reviews.length > 3) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        '/reviews_list',
                        arguments: {
                          'routeId': widget.ruta.rutaId,
                          'routeName': _routeName(),
                        },
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber.shade50,
                      foregroundColor: Colors.amber.shade700,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('See More Reviews'),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildReviewCard(Map<String, dynamic> review) {
    final rating = review['calificacion'] ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: List.generate(5, (index) {
              return Icon(
                index < rating ? Icons.star : Icons.star_border,
                color: Colors.amber.shade700,
                size: 16,
              );
            }),
          ),
          const SizedBox(height: 8),
          Text(
            review['texto_experiencia'] ?? 'No review text',
            style: const TextStyle(fontSize: 14),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// ----------------------------------------------------
// SMALL HELPERS
// ----------------------------------------------------

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 28),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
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
