import 'dart:io';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart';
import '../core/services/crypto_service..dart';

class QRScannerPage extends StatefulWidget {
  const QRScannerPage({super.key});

  @override
  State<QRScannerPage> createState() => _QRScannerPageState();
}

class _QRScannerPageState extends State<QRScannerPage> {
  String decryptedText = "Scan a QR code";

  final MobileScannerController controller = MobileScannerController();
  final ImagePicker _picker = ImagePicker();
  final BarcodeScanner _mlkitScanner = BarcodeScanner();

  void _onDetect(BarcodeCapture capture) {
    for (final barcode in capture.barcodes) {
      final encrypted = barcode.rawValue;
      if (encrypted != null) {
        try {
          final decrypted = CryptoService.decryptText(encrypted);
          setState(() {
            decryptedText = decrypted;
          });
        } catch (e) {
          setState(() {
            decryptedText = "❌ Invalid QR code";
          });
        }
      }
    }
  }

  Future<void> _scanFromGallery() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
      if (pickedFile == null) return;

      final inputImage = InputImage.fromFilePath(pickedFile.path);
      final barcodes = await _mlkitScanner.processImage(inputImage);

      if (barcodes.isEmpty) {
        setState(() {
          decryptedText = "❌ No QR found in image";
        });
        return;
      }

      for (final barcode in barcodes) {
        final encrypted = barcode.rawValue;
        if (encrypted != null) {
          try {
            final decrypted = CryptoService.decryptText(encrypted);
            setState(() {
              decryptedText = decrypted;
            });
          } catch (e) {
            setState(() {
              decryptedText = "❌ Invalid QR code";
            });
          }
        }
      }
    } catch (e) {
      setState(() {
        decryptedText = "❌ Error scanning image: $e";
      });
    }
  }

  @override
  void dispose() {
    controller.dispose();
    _mlkitScanner.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("QR Scanner"),
        actions: [
          IconButton(
            icon: const Icon(Icons.photo),
            tooltip: "Pick from Gallery",
            onPressed: _scanFromGallery,
          ),
        ],
      ),
      body: Stack(
        children: [
          /// Camera Preview
          MobileScanner(
            controller: controller,
            onDetect: _onDetect,
            fit: BoxFit.cover,
          ),

          /// Overlay frame
          Align(
            alignment: Alignment.center,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.greenAccent, width: 3),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),

          /// Result text
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              color: Colors.black54,
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              child: Text(
                decryptedText,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}
