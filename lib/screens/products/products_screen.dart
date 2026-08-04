import 'dart:io';

import 'package:flutter/material.dart';

import '../../models/product.dart';
import '../../repositories/product_repository.dart';
import 'product_details_screen.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() =>
      _ProductsScreenState();
}

class _ProductsScreenState
    extends State<ProductsScreen> {
  final ProductRepository repository =
      ProductRepository();

  List<Product> products = [];

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  Future<void> loadProducts() async {
    final result =
        await repository.getAllProducts();

    if (!mounted) return;

    setState(() {
      products = result;
      loading = false;
    });
  }

  Future<void> _delete(
      Product product) async {
    final confirm =
        await showDialog<bool>(
              context: context,
              builder: (_) => AlertDialog(
                title: const Text(
                    "Delete Product"),
                content: const Text(
                  "Are you sure you want to delete this product?",
                ),
                actions: [
                  TextButton(
                    onPressed: () =>
                        Navigator.pop(
                            context, false),
                    child:
                        const Text("Cancel"),
                  ),
                  FilledButton(
                    onPressed: () =>
                        Navigator.pop(
                            context, true),
                    child:
                        const Text("Delete"),
                  ),
                ],
              ),
            ) ??
            false;

    if (!confirm) return;

    await repository.deleteProduct(
      product.id,
    );

    await loadProducts();

    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(
      const SnackBar(
        content: Text(
          "Product deleted",
        ),
      ),
    );
  }

  Widget _thumbnail(
      Product product) {
    if (product.coverImage != null &&
        File(product.coverImage!)
            .existsSync()) {
      return ClipRRect(
        borderRadius:
            BorderRadius.circular(8),
        child: Image.file(
          File(product.coverImage!),
          width: 60,
          height: 60,
          fit: BoxFit.cover,
        ),
      );
    }

    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius:
            BorderRadius.circular(8),
      ),
      child: const Icon(
        Icons.inventory_2,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Products (${products.length})",
        ),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: loadProducts,
        child: loading
            ? const Center(
                child:
                    CircularProgressIndicator(),
              )
            : products.isEmpty
                ? ListView(
                    children: const [
                      SizedBox(
                          height: 150),
                      Icon(
                        Icons
                            .inventory_2_outlined,
                        size: 90,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 16),
                      Center(
                        child: Text(
                          "No Products Found",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                      ),
                      SizedBox(height: 8),
                      Center(
                        child: Text(
                          "Scan a barcode to add your first product.",
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    physics:
                        const AlwaysScrollableScrollPhysics(),
                    itemCount:
                        products.length,
                    itemBuilder:
                        (context, index) {
                      final product =
                          products[index];                      return Card(
                        margin:
                            const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: ListTile(
                          leading: _thumbnail(product),
                          title: Text(
                            product.name.isEmpty
                                ? "Unnamed Product"
                                : product.name,
                            maxLines: 1,
                            overflow:
                                TextOverflow.ellipsis,
                          ),
                          subtitle: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(product.barcode),
                              if (product
                                  .sectionId
                                  .isNotEmpty)
                                Text(
                                  "Section: ${product.sectionId}",
                                ),
                              Text(
                                "${product.images.length} image(s)",
                              ),
                            ],
                          ),
                          trailing:
                              PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value ==
                                  "delete") {
                                _delete(product);
                              }

                              if (value ==
                                  "edit") {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        ProductDetailsScreen(
                                      product:
                                          product,
                                    ),
                                  ),
                                ).then((_) {
                                  loadProducts();
                                });
                              }
                            },
                            itemBuilder: (_) =>
                                const [
                              PopupMenuItem(
                                value: "edit",
                                child: Text("Edit"),
                              ),
                              PopupMenuItem(
                                value: "delete",
                                child:
                                    Text("Delete"),
                              ),
                            ],
                          ),

                          onTap: () async {
                            final result =
                                await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    ProductDetailsScreen(
                                  product:
                                      product,
                                ),
                              ),
                            );

                            if (result == true) {
                              loadProducts();
                            }
                          },
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}