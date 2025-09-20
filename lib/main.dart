import 'package:flutter/material.dart';
import 'package:qr_generator/views/qr_generator.dart';
import 'package:qr_generator/views/qr_scanner.dart';

void main() {
  runApp(const CryptoQRApp());
}

class CryptoQRApp extends StatelessWidget {
  const CryptoQRApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Crypto QR Tool',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  final _pages = [const QRGeneratorPage(), const QRScannerPage()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.qr_code), label: "Generator"),
          BottomNavigationBarItem(icon: Icon(Icons.qr_code_scanner), label: "Scanner"),
        ],
      ),
    );
  }
}
