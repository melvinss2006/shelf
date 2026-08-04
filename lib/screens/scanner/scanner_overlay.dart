import 'package:flutter/material.dart';

class ScannerOverlay extends StatelessWidget {
  const ScannerOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          // Top
          Align(
            alignment: Alignment.topCenter,
            child: Container(
              height: MediaQuery.of(context).size.height * 0.18,
              color: Colors.black54,
            ),
          ),

          // Bottom
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: MediaQuery.of(context).size.height * 0.22,
              color: Colors.black54,
            ),
          ),

          // Left
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: 40,
              color: Colors.black54,
            ),
          ),

          // Right
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              width: 40,
              color: Colors.black54,
            ),
          ),

          Center(
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.greenAccent,
                  width: 3,
                ),
              ),
            ),
          ),

          const Align(
            alignment: Alignment(0, 0.33),
            child: Text(
              "Align barcode inside the box",
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}