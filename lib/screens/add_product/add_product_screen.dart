import 'dart:io';

import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../../models/product.dart';
import '../../models/section.dart';
import '../../repositories/product_repository.dart';
import '../../repositories/section_repository.dart';
import '../../services/image_service.dart';

class AddProductScreen extends StatefulWidget {
  /// Optional barcode.
  /// If opened from scanner, barcode will be passed.
  /// If opened from dashboard, it can be empty.
  final String? barcode;

  const AddProductScreen({
    super.key,
    this.barcode,
  });

  @override
  State<AddProductScreen> createState() =>
      _AddProductScreenState();
}

class _AddProductScreenState
    extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();

  final ProductRepository repository =
      ProductRepository();

  final SectionRepository sectionRepository =
      SectionRepository();

  final _barcodeController =
      TextEditingController();

  final _nameController =
      TextEditingController();

  final _descriptionController =
      TextEditingController();

  final List<String> images = [];

  List<ShelfSection> sections = [];

  String? selectedSection;

  bool loadingSections = true;

  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    // Barcode is optional now.
    _barcodeController.text =
        widget.barcode ?? "";

    loadSections();

    // Automatically open camera only
    // when barcode came from scanner.
    if ((widget.barcode ?? "").isNotEmpty) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) {
        _camera();
      });
    }
  }

  Future<void> loadSections() async {
    final data =
        await sectionRepository.getAllSections();

    if (!mounted) return;

    setState(() {
      sections = data;
      loadingSections = false;
    });
  }

  @override
  void dispose() {
    _barcodeController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _camera() async {
    final image =
        await ImageService.captureImage();

    if (image != null && mounted) {
      setState(() {
        images.add(image);
      });
    }
  }

  Future<void> _gallery() async {
    final selected =
        await ImageService.pickMultipleImages();

    if (selected.isNotEmpty && mounted) {
      setState(() {
        images.addAll(selected);
      });
    }
  }

  Future<void> _deleteImage(int index) async {
    await ImageService.deleteImage(
      images[index],
    );

    if (!mounted) return;

    setState(() {
      images.removeAt(index);
    });
  }

  Future<void> _save() async {
    if (isSaving) return;

    setState(() {
      isSaving = true;
    });

    try {
      final now = DateTime.now();

      final product = Product(
        id: const Uuid().v4(),
        barcode:
            _barcodeController.text.trim(),
        name: _nameController.text.trim(),
        sectionId:
            selectedSection ?? "",
        description:
            _descriptionController.text.trim(),
        images: images,
        coverImage: images.isEmpty
            ? null
            : images.first,
        createdAt: now,
        updatedAt: now,
      );

      await repository.insertProduct(
        product,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text(
            "Product saved successfully.",
          ),
        ),
      );

      Navigator.pop(context);
    } catch (_) {
      final duplicate =
          await repository
              .getProductByBarcode(
        _barcodeController.text.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          backgroundColor: Colors.orange,
          content: Text(
            duplicate == null
                ? "Unable to save product."
                : "Barcode already exists.",
          ),
        ),
      );

      if (duplicate != null) {
        Navigator.pop(context);
      }
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }

  }

  Widget _textField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool readOnly = false,
    int maxLines = 1,
  }) {
    return Padding(
      padding:
          const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        readOnly: readOnly,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }  Widget _imageGrid() {
    if (images.isEmpty) {
      return Container(
        height: 180,
        decoration: BoxDecoration(
          border: Border.all(
            color: Colors.grey.shade400,
          ),
          borderRadius:
              BorderRadius.circular(12),
        ),
        child: const Center(
          child: Text(
            "No Images Added",
            style: TextStyle(fontSize: 16),
          ),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics:
          const NeverScrollableScrollPhysics(),
      itemCount: images.length,
      gridDelegate:
          const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemBuilder: (context, index) {
        return Stack(
          fit: StackFit.expand,
          children: [
            ClipRRect(
              borderRadius:
                  BorderRadius.circular(12),
              child: Image.file(
                File(images[index]),
                fit: BoxFit.cover,
              ),
            ),
            if (index == 0)
              const Positioned(
                left: 5,
                top: 5,
                child: Chip(
                  label: Text(
                    "Cover",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                    ),
                  ),
                  backgroundColor:
                      Colors.green,
                  visualDensity:
                      VisualDensity.compact,
                ),
              ),
            Positioned(
              right: 5,
              top: 5,
              child: CircleAvatar(
                radius: 14,
                backgroundColor:
                    Colors.black54,
                child: IconButton(
                  padding: EdgeInsets.zero,
                  iconSize: 16,
                  color: Colors.white,
                  icon: const Icon(
                    Icons.close,
                  ),
                  onPressed: () =>
                      _deleteImage(index),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            const Text("New Product"),
        centerTitle: true,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding:
              const EdgeInsets.all(18),
          children: [
            ElevatedButton.icon(
              onPressed: _camera,
              icon: const Icon(
                Icons.camera_alt,
              ),
              label: const Text(
                "Add More Photos",
              ),
            ),

            const SizedBox(height: 12),

            ElevatedButton.icon(
              onPressed: _gallery,
              icon: const Icon(
                Icons.photo_library,
              ),
              label: const Text(
                "Select From Gallery",
              ),
            ),

            const SizedBox(height: 18),

            _imageGrid(),

            const SizedBox(height: 24),

            _textField(
              controller:
                  _barcodeController,
              label: "Barcode",
              icon: Icons.qr_code,
              // Editable when manually adding
              readOnly:
                  widget.barcode != null,
            ),

            _textField(
              controller:
                  _nameController,
              label:
                  "Product Name (Optional)",
              icon:
                  Icons.inventory_2,
            ),

            Padding(
              padding:
                  const EdgeInsets.only(
                bottom: 16,
              ),
              child: loadingSections
                  ? const Center(
                      child:
                          CircularProgressIndicator(),
                    )
                  : DropdownButtonFormField<
                      String>(
                      initialValue:
                          selectedSection,
                      decoration:
                          InputDecoration(
                        labelText:
                            "Section (Optional)",
                        prefixIcon:
                            const Icon(
                          Icons.folder,
                        ),
                        border:
                            OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(
                                  12),
                        ),
                      ),
                      items: [
                        const DropdownMenuItem<
                            String>(
                          value: null,
                          child: Text(
                            "No Section",
                          ),
                        ),
                        ...sections.map(
                          (section) =>
                              DropdownMenuItem<
                                  String>(
                            value:
                                section.name,
                            child: Text(
                              section.name,
                            ),
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          selectedSection =
                              value;
                        });
                      },
                    ),
            ),

            _textField(
              controller:
                  _descriptionController,
              label:
                  "Description (Optional)",
              icon:
                  Icons.description,
              maxLines: 4,
            ),

            const SizedBox(height: 24),

            FilledButton.icon(
              onPressed:
                  isSaving ? null : _save,
              icon: isSaving
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child:
                          CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(
                      Icons.check,
                    ),
              label: Text(
                isSaving
                    ? "Saving..."
                    : "Save Product",
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}