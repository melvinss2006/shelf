import 'package:flutter/material.dart';

import '../../services/backup_service.dart';

class BackupRestoreScreen extends StatefulWidget {
  const BackupRestoreScreen({
    super.key,
  });

  @override
  State<BackupRestoreScreen> createState() =>
      _BackupRestoreScreenState();
}

class _BackupRestoreScreenState
    extends State<BackupRestoreScreen> {
  bool loading = false;

  Future<void> _createBackup() async {
    setState(() {
      loading = true;
    });

    try {
      final path =
          await BackupService.instance
              .createBackup();

      if (!mounted) return;

      if (path != null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(
          SnackBar(
            content: Text(
              "Backup created successfully\n$path",
            ),
            backgroundColor:
                Colors.green,
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            "Backup failed.",
          ),
          backgroundColor: Colors.red,
        ),
      );
    }

    setState(() {
      loading = false;
    });
  }

  Future<void> _restoreBackup() async {
    final confirm =
        await showDialog<bool>(
              context: context,
              builder: (_) => AlertDialog(
                title:
                    const Text("Restore Backup"),
                content: const Text(
                  "Current data will be replaced.\nContinue?",
                ),
                actions: [
                  TextButton(
                    onPressed: () =>
                        Navigator.pop(
                      context,
                      false,
                    ),
                    child:
                        const Text("Cancel"),
                  ),
                  FilledButton(
                    onPressed: () =>
                        Navigator.pop(
                      context,
                      true,
                    ),
                    child:
                        const Text("Restore"),
                  ),
                ],
              ),
            ) ??
            false;

    if (!confirm) return;

    setState(() {
      loading = true;
    });

    final success =
        await BackupService.instance
            .restoreBackup();

    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(
      SnackBar(
        content: Text(
          success
              ? "Backup restored successfully."
              : "Restore failed.",
        ),
        backgroundColor: success
            ? Colors.green
            : Colors.red,
      ),
    );

    setState(() {
      loading = false;
    });
  }  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Backup & Restore"),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: const [
                  Icon(
                    Icons.backup,
                    size: 70,
                    color: Colors.blue,
                  ),
                  SizedBox(height: 12),
                  Text(
                    "Backup your Shelf database and product images.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 25),

          SizedBox(
            height: 55,
            child: FilledButton.icon(
              onPressed:
                  loading ? null : _createBackup,
              icon: const Icon(Icons.save),
              label: const Text(
                "Create Backup",
              ),
            ),
          ),

          const SizedBox(height: 16),

          SizedBox(
            height: 55,
            child: FilledButton.icon(
              onPressed:
                  loading ? null : _restoreBackup,
              icon: const Icon(Icons.restore),
              label: const Text(
                "Restore Backup",
              ),
            ),
          ),

          const SizedBox(height: 30),

          if (loading)
            const Center(
              child:
                  CircularProgressIndicator(),
            ),

          const SizedBox(height: 30),

          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    "Notes",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    "• Backup includes the SQLite database.",
                  ),
                  SizedBox(height: 6),
                  Text(
                    "• Product images are included.",
                  ),
                  SizedBox(height: 6),
                  Text(
                    "• Restoring replaces current data.",
                  ),
                  SizedBox(height: 6),
                  Text(
                    "• Keep backups in a safe location.",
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