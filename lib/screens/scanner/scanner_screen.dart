import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:vibration/vibration.dart';

import '../add_product/add_product_screen.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen>
    with SingleTickerProviderStateMixin {
  final MobileScannerController controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    returnImage: false,
  );

  bool scanned = false;
  bool processing = false;
  bool torchOn = false;

  late AnimationController _laserController;

  @override
  void initState() {
    super.initState();

    _laserController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  Future<void> _onDetect(
    BarcodeCapture capture,
  ) async {
    if (processing || scanned) return;

    final Barcode? barcode = capture.barcodes.firstOrNull;

    if (barcode == null) return;

    final String? value = barcode.rawValue;

    if (value == null || value.trim().isEmpty) {
      return;
    }

    processing = true;
    scanned = true;

    setState(() {});

    try {
      await controller.stop();

      if (await Vibration.hasVibrator()) {
        await Vibration.vibrate(
          duration: 150,
          amplitude: 180,
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).hideCurrentSnackBar();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          duration: Duration(milliseconds: 900),
          behavior: SnackBarBehavior.floating,
          content: Row(
            children: [
              Icon(
                Icons.check_circle,
                color: Colors.white,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  "Product barcode detected successfully",
                ),
              ),
            ],
          ),
        ),
      );

      await Future.delayed(
        const Duration(milliseconds: 700),
      );

      if (!mounted) return;

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AddProductScreen(
            barcode: value,
          ),
        ),
      );
    } finally {
      processing = false;
      scanned = false;

      if (mounted) {
        controller.start();
        setState(() {});
      }
    }
  }

  @override
  void dispose() {
    _laserController.dispose();
    controller.dispose();
    super.dispose();
  }  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Scan Barcode"),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: "Flash",
            icon: Icon(
              Icons.flash_on,
              color: torchOn ? Colors.amber : Colors.white,
            ),
            onPressed: () async {
              await controller.toggleTorch();
              setState(() {
                torchOn = !torchOn;
              });
            },
          ),
          IconButton(
            tooltip: "Switch Camera",
            icon: const Icon(Icons.cameraswitch),
            onPressed: () async {
              await controller.switchCamera();
            },
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: controller,
            onDetect: _onDetect,
          ),

          Container(
            color: Colors.black.withOpacity(0.25),
          ),

          Center(
            child: SizedBox(
              width: 280,
              height: 180,
              child: Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.green,
                        width: 3,
                      ),
                    ),
                  ),

                  AnimatedBuilder(
                    animation: _laserController,
                    builder: (context, child) {
                      return Positioned(
                        top: _laserController.value * 170,
                        left: 10,
                        right: 10,
                        child: Container(
                          height: 3,
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius:
                                BorderRadius.circular(20),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.red,
                                blurRadius: 12,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          const Positioned(
            top: 90,
            left: 20,
            right: 20,
            child: Column(
              children: [
                Icon(
                  Icons.qr_code_scanner,
                  size: 60,
                  color: Colors.white,
                ),
                SizedBox(height: 10),
                Text(
                  "Point the camera at a barcode",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  "The barcode will be detected automatically",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),

          const Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: Card(
              elevation: 8,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Colors.green,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        "Align the barcode inside the green box. Scanning starts automatically.",
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          if (processing)
            Container(
              color: Colors.black54,
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 20),
                    Text(
                      "Barcode detected\nOpening product...",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}