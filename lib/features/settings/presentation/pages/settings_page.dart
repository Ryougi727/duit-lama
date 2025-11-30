import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:open_filex/open_filex.dart';

import '../../../../common/constants/app_padding.dart';
import '../../../../common/ui/glass/glass_background.dart';
import '../../../../common/ui/glass/glass_appbar.dart';
import '../../../../common/ui/glass/glass_card.dart';
import '../../../../services/backup/backup_service.dart';
import '../../../../services/backup/permission_service.dart';
import '../../controller/settings_controller.dart';
import '../../../transactions/data/models/transaction_model.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  @override
  Widget build(BuildContext context) {
    final c = Provider.of<SettingsController>(context);

    return GlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: const GlassAppBar(title: "Settings"),
        body: Padding(
          padding: AppPadding.screen,
          child: ListView(
            children: [
              // ===== THEME =====
              GlassCard(
                borderColor: Colors.white.withOpacity(0.2),
                borderRadius: 14,
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Theme",
                        style: TextStyle(fontSize: 18, color: Colors.white)),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      value: c.isDarkMode,
                      onChanged: c.setDarkMode,
                      activeThumbColor: Colors.greenAccent,
                      title: const Text("Dark Mode",
                          style:
                              TextStyle(fontSize: 15, color: Colors.white70)),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ===== BACKUP & RESTORE =====
              GlassCard(
                borderColor: Colors.white.withOpacity(0.2),
                borderRadius: 14,
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Backup & Restore",
                        style: TextStyle(fontSize: 18, color: Colors.white)),
                    const SizedBox(height: 16),

                    // Backup JSON
                    ListTile(
                      leading: const Icon(Icons.file_download,
                          color: Colors.white70),
                      title: const Text("Backup JSON",
                          style: TextStyle(color: Colors.white)),
                      onTap: () async {
                        if (!await PermissionService.requestStorage()) {
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content:
                                      Text("Izin storage ditolak.")));
                          return;
                        }

                        final data = await c.backup();
                        final file = await BackupService.exportJsonToFile(data);

                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("JSON tersimpan: ${file.path}")));

                        OpenFilex.open(file.path);
                      },
                    ),

                    // Backup CSV
                    ListTile(
                      leading:
                          const Icon(Icons.table_chart, color: Colors.white70),
                      title: const Text("Backup CSV",
                          style: TextStyle(color: Colors.white)),
                      onTap: () async {
                        if (!await PermissionService.requestStorage()) {
                          return;
                        }

                        final data = await c.backup();
                        final file = await BackupService.exportCsv(data);

                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text("CSV tersimpan: ${file.path}")));

                        OpenFilex.open(file.path);
                      },
                    ),

                    // Backup PDF
                    ListTile(
                      leading: const Icon(Icons.picture_as_pdf,
                          color: Colors.white70),
                      title: const Text("Backup PDF",
                          style: TextStyle(color: Colors.white)),
                      onTap: () async {
                        if (!await PermissionService.requestStorage()) return;

                        final data = await c.backup();
                        final file = await BackupService.exportPdf(data);

                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text("PDF tersimpan: ${file.path}")));

                        OpenFilex.open(file.path);
                      },
                    ),

                    const SizedBox(height: 6),

                    // Restore JSON
                    ListTile(
                      leading: const Icon(Icons.upload_file,
                          color: Colors.white70),
                      title: const Text("Restore dari JSON",
                          style: TextStyle(color: Colors.white)),
                      onTap: () async {
                        final result = await FilePicker.platform.pickFiles(
                          type: FileType.custom,
                          allowedExtensions: ['json'],
                        );

                        if (result == null) return;

                        final file = File(result.files.single.path!);
                        final content = await file.readAsString();
                        final List<TransactionModel> restored =
                            BackupService.importJsonString(content);

                        await c.restore(restored);

                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text("Restore berhasil!")));
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ===== DANGER ZONE =====
              GlassCard(
                borderColor: Colors.white.withOpacity(0.2),
                borderRadius: 14,
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Danger Zone",
                        style: TextStyle(fontSize: 18, color: Colors.redAccent)),
                    const SizedBox(height: 14),
                    ListTile(
                      leading: const Icon(Icons.delete_forever,
                          color: Colors.redAccent),
                      title: const Text("Hapus Semua Data",
                          style: TextStyle(color: Colors.white)),
                      onTap: () async {
                        final ok = await showDialog<bool>(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: const Text("Hapus Semua?"),
                            content: const Text(
                                "Semua transaksi akan terhapus permanen."),
                            actions: [
                              TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context, false),
                                  child: const Text("Batal")),
                              TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context, true),
                                  child: const Text("Hapus")),
                            ],
                          ),
                        );

                        if (ok == true) {
                          await c.clearAll();
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text("Data terhapus.")));
                        }
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ===== ABOUT =====
              GlassCard(
                borderColor: Colors.white.withOpacity(0.2),
                borderRadius: 14,
                padding: const EdgeInsets.all(18),
                child: ListTile(
                  leading:
                      const Icon(Icons.info_outline, color: Colors.white70),
                  title: const Text("About App",
                      style: TextStyle(color: Colors.white)),
                  subtitle: const Text(
                      "Aplikasi manajemen keuangan premium (Glassmorphism UI).\nMade with Flutter & Hive.",
                      style: TextStyle(color: Colors.white70)),
                  onTap: () {
                    showAboutDialog(
                      context: context,
                      applicationName: "Finance Premium App",
                      applicationVersion: "1.0.0",
                      applicationIcon: const Icon(Icons.account_balance_wallet),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
