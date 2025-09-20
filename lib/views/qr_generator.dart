import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/services/crypto_service..dart';

class QRGeneratorPage extends StatefulWidget {
  const QRGeneratorPage({super.key});

  @override
  State<QRGeneratorPage> createState() => _QRGeneratorPageState();
}

class _QRGeneratorPageState extends State<QRGeneratorPage> {
  final TextEditingController yearController = TextEditingController();
  final TextEditingController monthController = TextEditingController();
  final TextEditingController deviceNumController = TextEditingController();

  String? _encryptedText;
  String? _serial;
  List<String> _savedSerials = [];

  @override
  void initState() {
    super.initState();
    _loadSerials();
  }

  Future<void> _loadSerials() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _savedSerials = prefs.getStringList("serials") ?? [];
    });
  }

  Future<void> _saveSerial(String serial) async {
    final prefs = await SharedPreferences.getInstance();
    if (!_savedSerials.contains(serial)) {
      _savedSerials.add(serial);
      await prefs.setStringList("serials", _savedSerials);
      setState(() {}); // refresh drawer
    }
  }

  void _generateQR() {
    final year = yearController.text.trim();
    final month = monthController.text.trim();
    final deviceNum = deviceNumController.text.trim();

    if (year.isEmpty || month.isEmpty || deviceNum.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please enter all fields")));
      return;
    }

    final serial = "LAF-$year-$month-$deviceNum";
    final encrypted = CryptoService.encryptText(serial);

    setState(() {
      _serial = serial;
      _encryptedText = encrypted;
    });

    _saveSerial(serial);
  }

  Future<void> _generateNew() async {
    if (_savedSerials.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("No saved serials yet")));
      return;
    }

    final lastSerial = _savedSerials.last; // get most recent
    final parts = lastSerial.split("-");
    if (parts.length == 4) {
      final year = parts[1];
      final month = parts[2];
      final lastDevice = int.tryParse(parts[3]) ?? 0;
      final newDevice = (lastDevice + 1).toString().padLeft(4, "0");

      yearController.text = year;
      monthController.text = month;
      deviceNumController.text = newDevice;

      _generateQR();
    }
  }

  Future<void> _saveToGallery() async {
    if (_encryptedText == null || _serial == null) return;

    final status = await Permission.photos.request();
    if (!status.isGranted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("❌ Permission denied")));
      return;
    }

    try {
      // Generate the QR code as an image
      final qrPainter = QrPainter(
        data: _encryptedText!,
        version: QrVersions.auto,
        gapless: true,
        color: Colors.black,
        emptyColor: Colors.white,
      );

      final qrImage = await qrPainter.toImage(400);

      final recorder = PictureRecorder();
      final canvas = Canvas(recorder);

      const totalSize = 500.0;
      final paint = Paint()..color = Colors.white;

      canvas.drawRect(const Rect.fromLTWH(0, 0, totalSize, totalSize), paint);

      const qrSize = 400.0;
      final offset = (totalSize - qrSize) / 2;
      canvas.drawImage(qrImage, Offset(offset, offset), Paint());

      final picture = recorder.endRecording();
      final finalImage = await picture.toImage(
        totalSize.toInt(),
        totalSize.toInt(),
      );

      final byteData = await finalImage.toByteData(format: ImageByteFormat.png);
      final pngBytes = byteData!.buffer.asUint8List();

      final result = await ImageGallerySaverPlus.saveImage(
        pngBytes,
        name: _serial,
      );

      if (result["isSuccess"]) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("✅ Saved as $_serial.png in Gallery")),
        );
      } else {
        throw "Save failed";
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("❌ Error saving: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("QR Generator")),
      drawer: Drawer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            DrawerHeader(
              child: Column(
                children: [
                  Text("Saved Serials", style: TextStyle(fontSize: 20)),
                  SizedBox(height: 10),
                  Image.asset(
                    'assets/images/qr-code (1).png',
                    height: 80,
                    width: 80,
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: _savedSerials.length,
                itemBuilder: (context, index) {
                  final serial = _savedSerials[index];
                  return ListTile(
                    leading: SizedBox(
                      width: 50,
                      height: 50,
                      child: QrImageView(
                        data: CryptoService.encryptText(serial),
                        version: QrVersions.auto,
                      ),
                    ),
                    title: Text(serial, style: const TextStyle(fontSize: 14)),
                    onTap: () {
                      final parts = serial.split("-");
                      yearController.text = parts[1];
                      monthController.text = parts[2];
                      deviceNumController.text = parts[3];
                      _generateQR();
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ),
            ListTile(
              leading: const Icon(Icons.add),
              title: const Text("Generate New"),
              onTap: () {
                Navigator.pop(context);
                _generateNew();
              },
            ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: yearController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  labelText: "Year (e.g. 2025)",
                ),
                keyboardType: TextInputType.number,
              ),
              SizedBox(height: 10,),
              TextField(
                controller: monthController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  labelText: "Month (e.g. 08)",
                ),
                keyboardType: TextInputType.number,
              ),
              SizedBox(height: 10,),
              TextField(
                controller: deviceNumController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  labelText: "Device Num (e.g. 0001)",
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _generateQR,
                child: const Text("Generate QR"),
              ),
              const SizedBox(height: 20),
              if (_encryptedText != null) ...[
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.all(16),
                  child: QrImageView(
                    data: _encryptedText!,
                    size: 200,
                    gapless: true,
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: _saveToGallery,
                  icon: const Icon(Icons.save_alt),
                  label: const Text("Save to Gallery"),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
