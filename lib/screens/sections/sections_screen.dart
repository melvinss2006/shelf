import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../../models/section.dart';
import '../../repositories/section_repository.dart';

class SectionsScreen extends StatefulWidget {
  const SectionsScreen({super.key});

  @override
  State<SectionsScreen> createState() =>
      _SectionsScreenState();
}

class _SectionsScreenState
    extends State<SectionsScreen> {
  final SectionRepository repository =
      SectionRepository();

  final TextEditingController controller =
      TextEditingController();

  final uuid = const Uuid();

  List<ShelfSection> sections = [];

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadSections();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> loadSections() async {
    final data =
        await repository.getAllSections();

    if (!mounted) return;

    setState(() {
      sections = data;
      loading = false;
    });
  }

  Future<void> showSectionDialog({
    ShelfSection? section,
  }) async {
    controller.text = section?.name ?? "";

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(
          section == null
              ? "Add Section"
              : "Edit Section",
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization:
              TextCapitalization.words,
          decoration:
              const InputDecoration(
            labelText: "Section Name",
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              controller.clear();
              Navigator.pop(context);
            },
            child: const Text("Cancel"),
          ),
          FilledButton(
            onPressed: () async {
              final name =
                  controller.text.trim();

              if (name.isEmpty) {
                return;
              }

              if (section == null &&
                  await repository
                      .sectionExists(name)) {
                if (!mounted) return;

                ScaffoldMessenger.of(context)
                    .showSnackBar(
                  const SnackBar(
                    content: Text(
                      "Section already exists.",
                    ),
                  ),
                );
                return;
              }

              final now =
                  DateTime.now()
                      .toIso8601String();

              if (section == null) {
                final newSection =
                    ShelfSection(
                  id: uuid.v4(),
                  name: name,
                  description: "",
                  createdAt: now,
                  updatedAt: now,
                );

                await repository
                    .insertSection(
                        newSection);
              } else {
                final updated =
                    section.copyWith(
                  name: name,
                  updatedAt: now,
                );

                await repository
                    .updateSection(
                        updated);
              }

              controller.clear();

              if (mounted) {
                Navigator.pop(context);
              }

              await loadSections();
            },
            child: Text(
              section == null
                  ? "Save"
                  : "Update",
            ),
          ),
        ],
      ),
    );
  }  Future<void> deleteSection(
    ShelfSection section,
  ) async {
    final count =
        await repository.getProductCount(
      section.name,
    );

    if (!mounted) return;

    if (count > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Cannot delete. $count product(s) belong to this section.",
          ),
        ),
      );
      return;
    }

    final confirm =
        await showDialog<bool>(
              context: context,
              builder: (_) => AlertDialog(
                title:
                    const Text("Delete Section"),
                content: Text(
                  "Delete '${section.name}'?",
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

    await repository.deleteSection(
      section.id,
    );

    await loadSections();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Sections (${sections.length})",
        ),
        centerTitle: true,
      ),
      floatingActionButton:
          FloatingActionButton(
        onPressed: () =>
            showSectionDialog(),
        child: const Icon(Icons.add),
      ),
      body: loading
          ? const Center(
              child:
                  CircularProgressIndicator(),
            )
          : sections.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment:
                        MainAxisAlignment
                            .center,
                    children: [
                      Icon(
                        Icons.folder_open,
                        size: 80,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 16),
                      Text(
                        "No Sections Added",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: loadSections,
                  child: ListView.builder(
                    physics:
                        const AlwaysScrollableScrollPhysics(),
                    itemCount:
                        sections.length,
                    itemBuilder:
                        (context, index) {
                      final section =
                          sections[index];

                      return FutureBuilder<int>(
                        future: repository
                            .getProductCount(
                          section.name,
                        ),
                        builder: (
                          context,
                          snapshot,
                        ) {
                          final count =
                              snapshot.data ??
                                  0;

                          return Card(
                            margin:
                                const EdgeInsets.symmetric(
                              horizontal:
                                  12,
                              vertical: 6,
                            ),
                            child: ListTile(
                              leading:
                                  CircleAvatar(
                                child: Text(
                                  "${index + 1}",
                                ),
                              ),
                              title: Text(
                                section.name,
                              ),
                              subtitle: Text(
                                "$count product(s)",
                              ),
                              trailing:
                                  PopupMenuButton<
                                      String>(
                                onSelected:
                                    (value) {
                                  if (value ==
                                      "edit") {
                                    showSectionDialog(
                                      section:
                                          section,
                                    );
                                  }

                                  if (value ==
                                      "delete") {
                                    deleteSection(
                                      section,
                                    );
                                  }
                                },
                                itemBuilder:
                                    (_) => const [
                                  PopupMenuItem(
                                    value:
                                        "edit",
                                    child: Text(
                                        "Edit"),
                                  ),
                                  PopupMenuItem(
                                    value:
                                        "delete",
                                    child: Text(
                                        "Delete"),
                                  ),
                                ],
                              ),
                              onTap: () =>
                                  showSectionDialog(
                                section:
                                    section,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
    );
  }
}