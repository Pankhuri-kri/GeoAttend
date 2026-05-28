import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:geopunch/services/qr_service.dart';
import 'package:geopunch/models/location_model.dart';
import 'package:geopunch/utils/app_theme.dart';

class QrGeneratorScreen extends StatefulWidget {
  final String employerId;

  const QrGeneratorScreen({
    super.key,
    required this.employerId,
  });

  @override
  State<QrGeneratorScreen> createState() => _QrGeneratorScreenState();
}

class _QrGeneratorScreenState extends State<QrGeneratorScreen> {
  final QrService _qrService = QrService();
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  String? _qrCode;
  String? _selectedLocationId;
  String? _selectedLocationName;

  Future<void> _generateQr() async {
    if (_selectedLocationId == null) return;

    final qr = await _qrService.generateQrCode(
      _selectedLocationId!,
      widget.employerId,
    );

    setState(() {
      _qrCode = qr;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Generate QR Code"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            StreamBuilder<QuerySnapshot>(
              stream: _db
                  .collection('locations')
                  .where('employerId', isEqualTo: widget.employerId)
                  .snapshots(),
              builder: (context, snapshot) {

                final locations = snapshot.data?.docs ?? [];

                return DropdownButtonFormField<String>(
                  value: _selectedLocationId,
                  hint: const Text("Select Office Location"),
                  items: locations.map((doc) {
                    final loc = OfficeLocation.fromFirestore(doc);

                    return DropdownMenuItem(
                      value: loc.id,
                      child: Text(loc.name),
                    );
                  }).toList(),
                  onChanged: (v) {
                    final selectedDoc =
                    locations.firstWhere((d) => d.id == v);

                    final loc = OfficeLocation.fromFirestore(selectedDoc);

                    setState(() {
                      _selectedLocationId = loc.id;
                      _selectedLocationName = loc.name;
                    });
                  },
                );
              },
            ),

            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: _generateQr,
              child: const Text("Generate QR"),
            ),

            const SizedBox(height: 30),

            if (_qrCode != null)
              Column(
                children: [

                  Text(
                    _selectedLocationName ?? "",
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),

                  const SizedBox(height: 20),

                  QrImageView(
                    data: _qrCode!,
                    size: 220,
                    backgroundColor: Colors.white,
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    "QR valid until midnight",
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}