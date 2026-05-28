import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geopunch/models/location_model.dart';
import 'package:geopunch/utils/app_theme.dart';
import 'package:uuid/uuid.dart';

class OfficeLocationsScreen extends StatefulWidget {
  final String employerId;

  const OfficeLocationsScreen({
    super.key,
    required this.employerId,
  });

  @override
  State<OfficeLocationsScreen> createState() =>
      _OfficeLocationsScreenState();
}

class _OfficeLocationsScreenState extends State<OfficeLocationsScreen> {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> _addLocationDialog() async {
    final nameCtrl = TextEditingController();
    final latCtrl = TextEditingController();
    final lngCtrl = TextEditingController();
    final radiusCtrl = TextEditingController(text: '100');

    // Preview state inside the dialog
    double? previewLat;
    double? previewLng;
    double previewRadius = 100;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(builder: (context, setDialogState) {
          void updatePreview() {
            final lat = double.tryParse(latCtrl.text.trim());
            final lng = double.tryParse(lngCtrl.text.trim());
            final radius = double.tryParse(radiusCtrl.text.trim());
            setDialogState(() {
              previewLat = lat;
              previewLng = lng;
              previewRadius = radius ?? 100;
            });
          }

          return AlertDialog(
            title: const Text('Add Office Location'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Office Name'),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: latCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                        decimal: true, signed: true),
                    decoration:
                        const InputDecoration(labelText: 'Latitude'),
                    onChanged: (_) => updatePreview(),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: lngCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                        decimal: true, signed: true),
                    decoration:
                        const InputDecoration(labelText: 'Longitude'),
                    onChanged: (_) => updatePreview(),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: radiusCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: 'Radius (meters)'),
                    onChanged: (_) => updatePreview(),
                  ),

                  const SizedBox(height: 16),

                  // ── Map preview ──────────────────────
                  if (previewLat != null && previewLng != null)
                    _MapPreview(
                      latitude: previewLat!,
                      longitude: previewLng!,
                      radiusMeters: previewRadius,
                    )
                  else
                    Container(
                      height: 160,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: const Center(
                        child: Text(
                          'Enter latitude & longitude\nto preview location',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: Colors.grey, fontSize: 13),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  try {
                    if (nameCtrl.text.isEmpty ||
                        latCtrl.text.isEmpty ||
                        lngCtrl.text.isEmpty ||
                        radiusCtrl.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Please fill all fields')),
                      );
                      return;
                    }

                    final location = OfficeLocation(
                      id: const Uuid().v4(),
                      name: nameCtrl.text.trim(),
                      latitude: double.parse(latCtrl.text.trim()),
                      longitude: double.parse(lngCtrl.text.trim()),
                      radiusMeters:
                          double.parse(radiusCtrl.text.trim()),
                      employerId: widget.employerId,
                    );

                    await _db
                        .collection('locations')
                        .doc(location.id)
                        .set(location.toFirestore());

                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content:
                                Text('Location added successfully')),
                      );
                      Navigator.pop(context);
                    }
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error: $e')),
                    );
                  }
                },
                child: const Text('Save'),
              ),
            ],
          );
        });
      },
    );
  }

  Future<void> _deleteLocation(String id) async {
    await _db.collection('locations').doc(id).delete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Office Locations')),
      floatingActionButton: FloatingActionButton(
        onPressed: _addLocationDialog,
        backgroundColor: AppTheme.primaryBlue,
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _db
            .collection('locations')
            .where('employerId', isEqualTo: widget.employerId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final locations = snapshot.data?.docs ?? [];

          if (locations.isEmpty) {
            return const Center(
                child: Text('No office locations added'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: locations.length,
            itemBuilder: (context, index) {
              final location =
                  OfficeLocation.fromFirestore(locations[index]);
              return _LocationCard(
                location: location,
                onDelete: () => _deleteLocation(location.id),
              );
            },
          );
        },
      ),
    );
  }
}

// ─── Location Card ─────────────────────────────────────────────────────────
class _LocationCard extends StatefulWidget {
  final OfficeLocation location;
  final VoidCallback onDelete;

  const _LocationCard(
      {required this.location, required this.onDelete});

  @override
  State<_LocationCard> createState() => _LocationCardState();
}

class _LocationCardState extends State<_LocationCard> {
  bool _showMap = false;

  @override
  Widget build(BuildContext context) {
    final loc = widget.location;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.location_on,
                  color: AppTheme.primaryBlue),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(loc.name,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600)),
                    Text(
                      '${loc.latitude.toStringAsFixed(5)}, '
                      '${loc.longitude.toStringAsFixed(5)}  •  '
                      '${loc.radiusMeters.toInt()}m radius',
                      style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  _showMap ? Icons.map : Icons.map_outlined,
                  color: AppTheme.primaryBlue,
                ),
                tooltip: 'Preview map',
                onPressed: () =>
                    setState(() => _showMap = !_showMap),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: widget.onDelete,
              ),
            ],
          ),

          // Inline map preview
          if (_showMap) ...[
            const SizedBox(height: 10),
            _MapPreview(
              latitude: loc.latitude,
              longitude: loc.longitude,
              radiusMeters: loc.radiusMeters,
            ),
          ],
        ],
      ),
    );
  }
}

// ─── Map Preview (canvas-based) ───────────────────────────────────────────────
class _MapPreview extends StatelessWidget {
  final double latitude;
  final double longitude;
  final double radiusMeters;

  const _MapPreview({
    required this.latitude,
    required this.longitude,
    required this.radiusMeters,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 180,
        color: const Color(0xFFE8F0E0),
        child: Stack(
          children: [
            // Simple tile-like background
            CustomPaint(
              painter: _MapPainter(
                radiusMeters: radiusMeters,
              ),
              child: Container(),
            ),

            // Center info
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Radius circle visual
                  const Icon(
                    Icons.location_on,
                    color: AppTheme.primaryBlue,
                    size: 36,
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.85),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '${latitude.toStringAsFixed(5)}, '
                          '${longitude.toStringAsFixed(5)}',
                          style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.primaryBlue),
                        ),
                        Text(
                          'Radius: ${radiusMeters.toInt()}m',
                          style: const TextStyle(
                              fontSize: 11,
                              color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Compass
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.8),
                  shape: BoxShape.circle,
                ),
                child: const Text('N',
                    style: TextStyle(
                        fontSize: 11, fontWeight: FontWeight.w800)),
              ),
            ),

            // Open in Maps hint
            Positioned(
              bottom: 6,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.85),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Tap map icon for preview',
                  style: TextStyle(
                      fontSize: 10, color: AppTheme.textSecondary),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  final double radiusMeters;

  _MapPainter({required this.radiusMeters});

  @override
  void paint(Canvas canvas, Size size) {
    // Draw grid lines (fake map tiles)
    final gridPaint = Paint()
      ..color = const Color(0xFFD0DFC8)
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 40) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += 40) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Draw radius circle
    final center = Offset(size.width / 2, size.height / 2);
    // Scale: 100m ≈ 50px (arbitrary for visual)
    final circleRadius = (radiusMeters / 100) * 50.0;
    final clampedRadius = circleRadius.clamp(20.0, 70.0);

    canvas.drawCircle(
      center,
      clampedRadius,
      Paint()
        ..color = AppTheme.primaryBlue.withOpacity(0.15)
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      center,
      clampedRadius,
      Paint()
        ..color = AppTheme.primaryBlue.withOpacity(0.6)
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(_MapPainter old) =>
      old.radiusMeters != radiusMeters;
}
