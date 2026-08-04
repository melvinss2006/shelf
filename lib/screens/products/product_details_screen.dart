import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/product.dart';
import '../../repositories/product_repository.dart';
import '../barcode/barcode_generator_screen.dart';
import 'edit_product_screen.dart';

class ProductDetailsScreen extends StatefulWidget {
  final Product product;

  const ProductDetailsScreen({
    super.key,
    required this.product,
  });

  @override
  State<ProductDetailsScreen> createState() =>
      _ProductDetailsScreenState();
}

class _ProductDetailsScreenState
    extends State<ProductDetailsScreen> {
  late Product product;

  final ProductRepository repository =
      ProductRepository();

  @override
  void initState() {
    super.initState();
    product = widget.product;
  }

  String formatDate(DateTime date) {
    return DateFormat(
      "dd MMM yyyy, hh:mm a",
    ).format(date);
  }

  Widget _infoTile({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(
        vertical: 6,
      ),
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(
          value.isEmpty ? "-" : value,
        ),
      ),
    );
  }

  Future<void> _editProduct() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditProductScreen(
          product: product,
        ),
      ),
    );

    if (result is Product && mounted) {
      setState(() {
        product = result;
      });
    }
  }

  Future<void> _deleteProduct() async {
    final confirm =
        await showDialog<bool>(
              context: context,
              builder: (_) => AlertDialog(
                title: const Text(
                  "Delete Product",
                ),
                content: const Text(
                  "Are you sure you want to delete this product?",
                ),
                actions: [
                  TextButton(
                    onPressed: () =>
                        Navigator.pop(
                      context,
                      false,
                    ),
                    child: const Text(
                      "Cancel",
                    ),
                  ),
                  FilledButton(
                    onPressed: () =>
                        Navigator.pop(
                      context,
                      true,
                    ),
                    child: const Text(
                      "Delete",
                    ),
                  ),
                ],
              ),
            ) ??
            false;

    if (!confirm) return;

    await repository.deleteProduct(
      product.id,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(
      const SnackBar(
        backgroundColor: Colors.red,
        content: Text(
          "Product deleted successfully",
        ),
      ),
    );

    Navigator.pop(
      context,
      true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Product Details",
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(
              Icons.edit,
            ),
            tooltip: "Edit",
            onPressed: _editProduct,
          ),
          IconButton(
            icon: const Icon(
              Icons.delete,
            ),
            tooltip: "Delete",
            onPressed: _deleteProduct,
          ),
        ],
      ),
      body: ListView(
        padding:
            const EdgeInsets.all(16),
        children: [
          if (product.images.isNotEmpty)
            SizedBox(
              height: 240,
              child: ListView.separated(
                scrollDirection:
                    Axis.horizontal,
                itemCount:
                    product.images.length,
                separatorBuilder:
                    (_, _) =>
                        const SizedBox(
                  width: 12,
                ),
                itemBuilder:
                    (context, index) {
                  final image =
                      product.images[index];

                  return GestureDetector(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (_) =>
                            Dialog(
                          insetPadding:
                              const EdgeInsets.all(
                                  16),
                          child:
                              InteractiveViewer(
                            child:
                                Image.file(
                              File(image),
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      );
                    },
                    child: ClipRRect(
                      borderRadius:
                          BorderRadius.circular(
                              12),
                      child: Image.file(
                        File(image),
                        width: 220,
                        fit: BoxFit.cover,
                        errorBuilder:
                            (_, _, _) =>
                                Container(
                          width: 220,
                          color: Colors
                              .grey.shade300,
                          child:
                              const Icon(
                            Icons
                                .broken_image,
                            size: 60,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            )
          else
            Container(
              height: 220,
              decoration:
                  BoxDecoration(
                color:
                    Colors.grey.shade200,
                borderRadius:
                    BorderRadius.circular(
                        12),
              ),
              child: const Center(
                child: Icon(
                  Icons.inventory_2,
                  size: 80,
                  color: Colors.grey,
                ),
              ),
            ),

          const SizedBox(height: 20),          _infoTile(
            icon: Icons.inventory_2_outlined,
            title: "Product Name",
            value: product.name.isEmpty
                ? "Unnamed Product"
                : product.name,
          ),

          _infoTile(
            icon: Icons.qr_code,
            title: "Barcode",
            value: product.barcode,
          ),

          _infoTile(
            icon: Icons.folder_outlined,
            title: "Section",
            value: product.sectionId,
          ),

          _infoTile(
            icon: Icons.description_outlined,
            title: "Description",
            value: product.description,
          ),

          _infoTile(
            icon: Icons.photo_library_outlined,
            title: "Images",
            value:
                "${product.images.length}",
          ),

          _infoTile(
            icon: Icons.calendar_today_outlined,
            title: "Created",
            value: formatDate(
              product.createdAt,
            ),
          ),

          _infoTile(
            icon: Icons.update,
            title: "Last Updated",
            value: formatDate(
              product.updatedAt,
            ),
          ),

          const SizedBox(height: 20),

          SizedBox(
            height: 55,
            child: FilledButton.icon(
              icon: const Icon(
                Icons.qr_code_2,
              ),
              label: const Text(
                "View Barcode",
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        BarcodeGeneratorScreen(
                      product: product,
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 12),

          SizedBox(
            height: 55,
            child: OutlinedButton.icon(
              icon: const Icon(
                Icons.edit,
              ),
              label: const Text(
                "Edit Product",
              ),
              onPressed: _editProduct,
            ),
          ),

          const SizedBox(height: 12),

          SizedBox(
            height: 55,
            child: OutlinedButton.icon(
              icon: const Icon(
                Icons.delete,
              ),
              label: const Text(
                "Delete Product",
              ),
              style:
                  OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
              ),
              onPressed: _deleteProduct,
            ),
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }
}