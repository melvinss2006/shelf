import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../repositories/product_repository.dart';
import '../../repositories/section_repository.dart';
import '../backup/backup_restore_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
  });

  Widget _tile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
    Color? color,
  }) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor:
              (color ?? Colors.blue)
                  .withOpacity(.15),
          child: Icon(
            icon,
            color: color ?? Colors.blue,
          ),
        ),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(
          Icons.chevron_right,
        ),
        onTap: onTap,
      ),
    );
  }

  Future<void> _showAbout(
      BuildContext context) async {
    showAboutDialog(
      context: context,
      applicationName: "Shelf",
      applicationVersion: "1.0.0",
      applicationLegalese:
          "Offline Supermarket Product Catalog",
    );
  }

  Future<void> _clearDatabase(
      BuildContext context) async {
    final confirm =
        await showDialog<bool>(
              context: context,
              builder: (_) => AlertDialog(
                title: const Text(
                  "Clear Database",
                ),
                content: const Text(
                  "This will permanently delete:\n\n"
                  "• All Products\n"
                  "• All Sections\n"
                  "• All Product Images\n\n"
                  "This action cannot be undone.",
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

    try {
      final productRepository =
          ProductRepository();

      final sectionRepository =
          SectionRepository();

      await productRepository
          .deleteAllProducts();

      await sectionRepository
          .deleteAllSections();

      final appDirectory =
          await getApplicationDocumentsDirectory();

      final imageDirectory = Directory(
        p.join(
          appDirectory.path,
          "product_images",
        ),
      );

      if (await imageDirectory.exists()) {
        await imageDirectory.delete(
          recursive: true,
        );
      }

      if (!context.mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          backgroundColor:
              Colors.green,
          content: Text(
            "Database cleared successfully.",
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          backgroundColor:
              Colors.red,
          content: Text(
            "Error: $e",
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Settings",
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding:
            const EdgeInsets.all(16),
        children: [          _tile(
            context: context,
            icon: Icons.backup,
            title: "Backup & Restore",
            subtitle:
                "Create or restore backups",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      const BackupRestoreScreen(),
                ),
              );
            },
          ),

          _tile(
            context: context,
            icon: Icons.storage,
            title: "Database",
            subtitle:
                "View database information",
            onTap: () {
              ScaffoldMessenger.of(context)
                  .showSnackBar(
                const SnackBar(
                  content: Text(
                    "Database statistics are available in the Dashboard.",
                  ),
                ),
              );
            },
          ),

          _tile(
            context: context,
            icon: Icons.info_outline,
            title: "About Shelf",
            subtitle:
                "Application information",
            onTap: () =>
                _showAbout(context),
          ),

          _tile(
            context: context,
            icon: Icons.delete_forever,
            color: Colors.red,
            title: "Clear Database",
            subtitle:
                "Delete all products, sections and images",
            onTap: () =>
                _clearDatabase(context),
          ),

          const SizedBox(height: 24),

          Card(
            child: Padding(
              padding:
                  const EdgeInsets.all(20),
              child: Column(
                children: const [
                  Icon(
                    Icons.inventory_2,
                    size: 52,
                    color: Colors.blue,
                  ),
                  SizedBox(height: 12),
                  Text(
                    "Shelf",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    "Version 1.0.0",
                  ),
                  SizedBox(height: 8),
                  Text(
                    "Offline Supermarket Product Catalog",
                    textAlign:
                        TextAlign.center,
                  ),
                  SizedBox(height: 12),
                  Divider(),
                  SizedBox(height: 8),
                  Text(
                    "Developed using Flutter",
                    style: TextStyle(
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}