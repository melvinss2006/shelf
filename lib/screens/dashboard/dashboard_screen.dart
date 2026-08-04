import 'package:flutter/material.dart';

import '../../repositories/product_repository.dart';
import '../../repositories/section_repository.dart';
import '../add_product/add_product_screen.dart';
import '../products/products_screen.dart';
import '../scanner/scanner_screen.dart';
import '../search/search_screen.dart';
import '../settings/settings_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
  });

  @override
  State<DashboardScreen> createState() =>
      _DashboardScreenState();
}

class _DashboardScreenState
    extends State<DashboardScreen> {
  final ProductRepository productRepository =
      ProductRepository();

  final SectionRepository sectionRepository =
      SectionRepository();

  int totalProducts = 0;
  int totalSections = 0;
  int productsWithImages = 0;
  int productsWithoutImages = 0;
  int productsWithoutSection = 0;

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadDashboard();
  }

  Future<void> loadDashboard() async {
    setState(() {
      loading = true;
    });

    final products =
        await productRepository.getAllProducts();

    final sections =
        await sectionRepository.getAllSections();

    totalProducts = products.length;
    totalSections = sections.length;

    productsWithImages = products
        .where((e) => e.images.isNotEmpty)
        .length;

    productsWithoutImages = products
        .where((e) => e.images.isEmpty)
        .length;

    productsWithoutSection = products
        .where(
          (e) =>
              e.sectionId.trim().isEmpty,
        )
        .length;

    if (mounted) {
      setState(() {
        loading = false;
      });
    }
  }

  Widget statCard({
    required IconData icon,
    required String title,
    required int value,
    required Color color,
  }) {
    return Card(
      child: Padding(
        padding:
            const EdgeInsets.all(16),
        child: Column(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor:
                  color.withOpacity(.15),
              child: Icon(
                icon,
                color: color,
                size: 30,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              value.toString(),
              style: const TextStyle(
                fontSize: 24,
                fontWeight:
                    FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              title,
              textAlign:
                  TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget actionButton({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      height: 55,
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: onTap,
        icon: Icon(icon),
        label: Text(text),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(
          child:
              CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title:
            const Text("Dashboard"),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: loadDashboard,
        child: ListView(
          padding:
              const EdgeInsets.all(16),
          children: [
            GridView.count(
              shrinkWrap: true,
              physics:
                  const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.15,
              children: [
                statCard(
                  icon:
                      Icons.inventory_2,
                  title:
                      "Products",
                  value:
                      totalProducts,
                  color:
                      Colors.blue,
                ),
                statCard(
                  icon: Icons.folder,
                  title:
                      "Sections",
                  value:
                      totalSections,
                  color:
                      Colors.orange,
                ),
                statCard(
                  icon: Icons.photo,
                  title:
                      "With Images",
                  value:
                      productsWithImages,
                  color:
                      Colors.green,
                ),
                statCard(
                  icon: Icons.image_not_supported,
                  title:
                      "Without Images",
                  value:
                      productsWithoutImages,
                  color:
                      Colors.red,
                ),
              ],
            ),

            const SizedBox(height: 20),            statCard(
              icon: Icons.folder_off,
              title: "Without Section",
              value: productsWithoutSection,
              color: Colors.purple,
            ),

            const SizedBox(height: 30),

            actionButton(
              icon: Icons.qr_code_scanner,
              text: "Scan Barcode",
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        const ScannerScreen(),
                  ),
                );

                loadDashboard();
              },
            ),

            const SizedBox(height: 12),

            actionButton(
              icon: Icons.add_box,
              text: "Add Product",
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        const AddProductScreen(),
                  ),
                );

                loadDashboard();
              },
            ),

            const SizedBox(height: 12),

            actionButton(
              icon: Icons.inventory_2_outlined,
              text: "View Products",
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        const ProductsScreen(),
                  ),
                );

                loadDashboard();
              },
            ),

            const SizedBox(height: 12),

            actionButton(
              icon: Icons.search,
              text: "Search Products",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        const SearchScreen(),
                  ),
                );
              },
            ),

            const SizedBox(height: 12),

            actionButton(
              icon: Icons.settings,
              text: "Settings",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        const SettingsScreen(),
                  ),
                );
              },
            ),

            const SizedBox(height: 30),

            Card(
              child: Padding(
                padding:
                    const EdgeInsets.all(18),
                child: Column(
                  children: [
                    const Icon(
                      Icons.analytics,
                      size: 50,
                      color: Colors.blue,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      "Shelf Dashboard",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Total Products : $totalProducts",
                    ),
                    Text(
                      "Total Sections : $totalSections",
                    ),
                    Text(
                      "Products With Images : $productsWithImages",
                    ),
                    Text(
                      "Products Without Images : $productsWithoutImages",
                    ),
                    Text(
                      "Products Without Section : $productsWithoutSection",
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}