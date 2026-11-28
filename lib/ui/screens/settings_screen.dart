import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../logic/providers/auth_provider.dart';
import '../../logic/providers/settings_provider.dart';
import '../widgets/custom_button.dart';

/// Screen managing local preferences, JSON export/import, security info, and logout.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _handleExportData(
      BuildContext context, SettingsProvider settings) async {
    final data = await settings.exportData();
    final jsonString = const JsonEncoder.withIndent('  ').convert(data);

    if (context.mounted) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Exported Local Data'),
          content: SizedBox(
            width: double.maxFinite,
            height: 260,
            child: SingleChildScrollView(
              child: SelectableText(
                jsonString,
                style: const TextStyle(fontSize: 11, fontFamily: 'monospace'),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    }
  }

  Future<void> _handleLogout(
    BuildContext context,
    AuthProvider authProvider,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log Out?'),
        content: const Text(
          'Are you sure you want to log out? Your progress will remain securely saved locally.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppConstants.berryRed,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Log Out', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await authProvider.logout();
      if (context.mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final settingsProvider = context.watch<SettingsProvider>();
    final authProvider = context.watch<AuthProvider>();
    final settings = settingsProvider.settings;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings & Preferences'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Experience Preferences Section
              const Text(
                'Learning Experience',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppConstants.textDark,
                ),
              ),
              const SizedBox(height: 10),

              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.black.withAlpha(15)),
                ),
                child: Column(
                  children: [
                    SwitchListTile(
                      title: const Text('Sound Effects'),
                      subtitle: const Text('Play fun audio clips on quiz answers'),
                      value: settings.soundEffectsEnabled,
                      activeThumbColor: AppConstants.primaryBlue,
                      onChanged: (val) =>
                          settingsProvider.updateSettings(soundEffects: val),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      title: const Text('Haptic Vibration'),
                      subtitle: const Text('Gentle vibrations on interactions'),
                      value: settings.hapticFeedbackEnabled,
                      activeThumbColor: AppConstants.primaryBlue,
                      onChanged: (val) =>
                          settingsProvider.updateSettings(haptics: val),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      title: const Text('Child-Friendly Mode'),
                      subtitle: const Text('Extra large text and bright colors'),
                      value: settings.childFriendlyMode,
                      activeThumbColor: AppConstants.primaryBlue,
                      onChanged: (val) =>
                          settingsProvider.updateSettings(childMode: val),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Data Management Section
              const Text(
                'Data & Backup',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppConstants.textDark,
                ),
              ),
              const SizedBox(height: 10),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.black.withAlpha(15)),
                ),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.file_download_rounded,
                          color: AppConstants.grassGreen),
                      title: const Text('Export Local JSON'),
                      subtitle: const Text('View and copy all application state'),
                      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                      onTap: () => _handleExportData(context, settingsProvider),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Security Transparency Section
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.black.withAlpha(10)),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.shield_rounded,
                            color: AppConstants.grassGreen, size: 22),
                        SizedBox(width: 8),
                        Text(
                          'Security & Privacy Guarantee',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppConstants.textDark,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Text(
                      '• 100% Offline: Zero HTTP clients, zero internet trackers, zero remote servers.\n'
                      '• Passwords hashed with PBKDF2-HMAC-SHA256 (10,000 iterations, 16-byte random salt).\n'
                      '• All learning progress, quiz attempts, and points are stored safely in local JSON files with automatic backups.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppConstants.textDark,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Logout Button
              CustomButton(
                text: 'Log Out',
                icon: Icons.logout_rounded,
                backgroundColor: AppConstants.berryRed,
                onPressed: () => _handleLogout(context, authProvider),
                width: double.infinity,
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
