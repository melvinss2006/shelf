import 'dart:io';

import 'package:flutter/material.dart';

import '../../models/product.dart';
import '../../models/section.dart';
import '../../repositories/product_repository.dart';
import '../../repositories/section_repository.dart';
import '../../services/image_service.dart';

class EditProductScreen extends StatefulWidget {
  final Product product;

  const EditProductScreen({
    super.key,
    required this.product,
  });

  @override
  State<EditProductScreen> createState() =>
      _EditProductScreenState();
}

class _EditProductScreenState
    extends State<EditProductScreen> {
  final _formKey = GlobalKey<FormState>();

  final ProductRepository repository =
      ProductRepository();

  final SectionRepository sectionRepository =
      SectionRepository();

  late TextEditingController _barcodeController;
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;

  List<ShelfSection> sections = [];
  String? selectedSection;

  late List<String> images;

  bool loadingSections = true;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    _barcodeController = TextEditingController(
      text: widget.product.barcode,
    );

    _nameController = TextEditingController(
      text: widget.product.name,
    );

    _descriptionController =
        TextEditingController(
      text: widget.product.description,
    );

    selectedSection =
        widget.product.sectionId.isEmpty
            ? null
            : widget.product.sectionId;

    images = List<String>.from(
      widget.product.images,
    );

    loadSections();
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

  Future<void> _deleteImage(
      int index) async {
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
      final updatedProduct =
          widget.product.copyWith(
        name: _nameController.text.trim(),
        sectionId: selectedSection ?? "",
        description:
            _descriptionController.text.trim(),
        images: images,
        coverImage:
            images.isEmpty ? null : images.first,
        updatedAt: DateTime.now(),
      );

      await repository.updateProduct(
        updatedProduct,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            "Product updated successfully",
          ),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(
        context,
        updatedProduct,
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            "Unable to update product.",
          ),
          backgroundColor: Colors.red,
        ),
      );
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
        height: 160,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.grey.shade400,
          ),
        ),
        child: const Center(
          child: Text("No Images Added"),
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
                  BorderRadius.circular(10),
              child: Image.file(
                File(images[index]),
                fit: BoxFit.cover,
              ),
            ),
            if (index == 0)
              const Positioned(
                left: 4,
                top: 4,
                child: Chip(
                  label: Text(
                    "Cover",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                    ),
                  ),
                  backgroundColor: Colors.green,
                  visualDensity:
                      VisualDensity.compact,
                ),
              ),
            Positioned(
              right: 4,
              top: 4,
              child: CircleAvatar(
                radius: 14,
                backgroundColor:
                    Colors.black54,
                child: IconButton(
                  padding: EdgeInsets.zero,
                  iconSize: 16,
                  color: Colors.white,
                  icon:
                      const Icon(Icons.close),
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
        title: const Text("Edit Product"),
        centerTitle: true,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding:
              const EdgeInsets.all(18),
          children: [
            FilledButton.icon(
              onPressed: _camera,
              icon: const Icon(
                  Icons.camera_alt),
              label:
                  const Text("Add Photo"),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _gallery,
              icon: const Icon(
                  Icons.photo_library),
              label:
                  const Text("Gallery"),
            ),
            const SizedBox(height: 18),

            _imageGrid(),

            const SizedBox(height: 24),

            _textField(
              controller:
                  _barcodeController,
              label: "Barcode",
              icon: Icons.qr_code,
              readOnly: true,
            ),

            _textField(
              controller: _nameController,
              label:
                  "Product Name (Optional)",
              icon: Icons
                  .inventory_2_outlined,
            ),

            Padding(
              padding:
                  const EdgeInsets.only(
                      bottom: 16),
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
                          Icons
                              .folder_outlined,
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
                            String?>(
                          value: null,
                          child: Text(
                              "No Section"),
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
                      ].cast<DropdownMenuItem<String>>(),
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
              icon: Icons
                  .description_outlined,
              maxLines: 4,
            ),

            const SizedBox(height: 24),

            SizedBox(
              height: 55,
              child: FilledButton.icon(
                onPressed: isSaving
                    ? null
                    : _save,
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
                        Icons.save),
                label: Text(
                  isSaving
                      ? "Updating..."
                      : "Update Product",
                ),
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}