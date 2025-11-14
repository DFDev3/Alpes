import 'package:flutter/material.dart';
import '../models/trail.dart';

class TrackPage extends StatefulWidget {
  final String language;
  final Trail trail;
  final VoidCallback onBack;
  final VoidCallback onReportAlert;
  final VoidCallback onLeaveExperience;

  const TrackPage({
    required this.language,
    required this.trail,
    required this.onBack,
    required this.onReportAlert,
    required this.onLeaveExperience,
    super.key,
  });

  @override
  State<TrackPage> createState() => _TrackPageState();
}

class _TrackPageState extends State<TrackPage> {
  late List<ElevationPoint> elevationData;

  @override
  void initState() {
    super.initState();
    elevationData = _generateElevationData();
  }

  // -----------------------------
  // Generate fake elevation profile
  // -----------------------------
  List<ElevationPoint> _generateElevationData() {
    final points = <ElevationPoint>[];
    final total = 20;
    final base = 1000.0;
    final maxElev = base + widget.trail.elevation;

    for (int i = 0; i <= total; i++) {
      final progress = i / total;
      final elevation = base +
          (widget.trail.elevation * progress) +
          (progress * 40 * (i % 3));

      points.add(
        ElevationPoint(
          distance: (widget.trail.distance * progress),
          elevation: elevation,
        ),
      );
    }
    return points;
  }

  // -----------------------------
  // Difficulty color helper
  // -----------------------------
  Color _difficultyColor() {
    switch (widget.trail.difficulty) {
      case "easy":
        return Colors.green;
      case "medium":
        return Colors.orange;
      case "hard":
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  // -----------------------------
  // UI
  // -----------------------------
  @override
  Widget build(BuildContext context) {
    final t = (String key) => getTranslation(widget.language, key);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Column(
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
                      Text(t("backToDashboard")),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        "Texto 1",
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
                        t(widget.trail.difficulty),
                        style: TextStyle(
                          color: _difficultyColor(),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  ],
                ),
                Text(
                  "Texto 2",
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),

          // MAP PLACEHOLDER
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.green[100],
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(
                    t("mapPlaceholder"),
                    style: const TextStyle(fontSize: 18, color: Colors.black54),
                  ),
                ),
              ),
            ),
          ),

          // TRAIL STATS
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _StatBox(label: t("distance"), value: "${widget.trail.distance} km"),
                _StatBox(label: t("duration"), value: "${widget.trail.duration} h"),
                _StatBox(label: t("elevation"), value: "${widget.trail.elevation} m"),
              ],
            ),
          ),

          // ELEVATION PROFILE
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.black12),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(Icons.terrain),
                      const SizedBox(width: 8),
                      Text(
                        t("elevationProfile"),
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      )
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 150,
                    child: Placeholder(), // replace with fl_chart later
                  ),
                ],
              ),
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
                    label: Text(t("reportAlert")),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: widget.onLeaveExperience,
                    icon: const Icon(Icons.star),
                    label: Text(t("leaveExperience")),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ----------------------------------------------------
// SMALL HELPERS
// ----------------------------------------------------

class _StatBox extends StatelessWidget {
  final String label;
  final String value;

  const _StatBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      ],
    );
  }
}

class ElevationPoint {
  final double distance;
  final double elevation;

  ElevationPoint({required this.distance, required this.elevation});
}



// ----------------------------------------------------
// TRANSLATION PLACEHOLDER
// ----------------------------------------------------
String getTranslation(String lang, String key) {
  // Replace with your actual logic
  return key;
}
