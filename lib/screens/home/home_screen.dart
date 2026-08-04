import 'package:flutter/material.dart';

import '../add_product/add_product_screen.dart';
import '../products/products_screen.dart';
import '../scanner/scanner_screen.dart';
import '../sections/sections_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Shelf"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            _buildCard(
              context,
              Icons.qr_code_scanner_rounded,
              "Scan Barcode",
              Colors.green,
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ScannerScreen(),
                  ),
                );
              },
            ),
            _buildCard(
              context,
              Icons.add_box_rounded,
              "Add Product",
              Colors.blue,
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AddProductScreen(
                      barcode: "",
                    ),
                  ),
                );
              },
            ),
            _buildCard(
              context,
              Icons.inventory_2_rounded,
              "Products",
              Colors.orange,
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ProductsScreen(),
                  ),
                );
              },
            ),
            _buildCard(
              context,
              Icons.folder_rounded,
              "Sections",
              Colors.purple,
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SectionsScreen(),
                  ),
                );
              },
            ),
            _buildCard(
              context,
              Icons.search_rounded,
              "Search",
              Colors.teal,
              () => _comingSoon(context),
            ),
            _buildCard(
              context,
              Icons.settings_rounded,
              "Settings",
              Colors.grey,
              () => _comingSoon(context),
            ),
          ],
        ),
      ),
    );
  }

  void _comingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Coming Soon"),
      ),
    );
  }

  Widget _buildCard(
    BuildContext context,
    IconData icon,
    String title,
    Color color,
    VoidCallback onTap,
  ) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment:
                MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor:
                    color.withOpacity(0.15),
                child: Icon(
                  icon,
                  color: color,
                  size: 34,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}