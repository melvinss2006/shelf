
import 'package:barcode_widget/barcode_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/product.dart';

class BarcodeGeneratorScreen extends StatelessWidget {
  final Product product;

  const BarcodeGeneratorScreen({
    super.key,
    required this.product,
  });

  Future<void> _copyBarcode(BuildContext context) async {
    await Clipboard.setData(
      ClipboardData(text: product.barcode),
    );

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Barcode copied'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Barcode Generator'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              product.name.isEmpty ? 'Unnamed Product' : product.name,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 30),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: BarcodeWidget(
                  barcode: Barcode.code128(),
                  data: product.barcode,
                  width: 300,
                  height: 120,
                  drawText: true,
                ),
              ),
            ),
            const SizedBox(height: 25),
            SelectableText(
              product.barcode,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () => _copyBarcode(context),
              icon: const Icon(Icons.copy),
              label: const Text('Copy Barcode'),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Save/Share version will be added next.'),
                  ),
                );
              },
              icon: const Icon(Icons.save),
              label: const Text('Save as Image'),
            ),
          ],
        ),
      ),
    );
  }
}
