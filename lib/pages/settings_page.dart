import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/providers.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        context.read<SettingsProvider>().loadSettings();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          const SizedBox(height: 8),
          _buildSectionHeader(theme, 'Appearance'),
          _buildThemeSettings(theme),
          const Divider(),
          _buildSectionHeader(theme, 'Notifications'),
          _buildReminderSettings(theme),
          const Divider(),
          _buildSectionHeader(theme, 'About'),
          _buildAboutSection(theme),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(ThemeData theme, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: theme.textTheme.titleMedium?.copyWith(
          color: theme.colorScheme.secondary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildThemeSettings(ThemeData theme) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return ListTile(
          leading: Icon(
            themeProvider.isDarkMode
                ? Icons.dark_mode_rounded
                : Icons.light_mode_rounded,
            color: theme.colorScheme.secondary,
          ),
          title: const Text('Dark Mode'),
          subtitle: Text(
            themeProvider.isDarkMode
                ? 'Dark theme enabled'
                : 'Light theme enabled',
          ),
          trailing: Switch(
            value: themeProvider.isDarkMode,
            onChanged: (value) {
              themeProvider.toggleTheme();
            },
          ),
        );
      },
    );
  }

  Widget _buildReminderSettings(ThemeData theme) {
    return Consumer<SettingsProvider>(
      builder: (context, settingsProvider, child) {
        return Column(
          children: [
            ListTile(
              leading: Icon(
                Icons.notifications_active_rounded,
                color: theme.colorScheme.secondary,
              ),
              title: const Text('Daily Reminder'),
              subtitle: const Text('Get notified at 11:00 AM for lunch'),
              trailing: Switch(
                value: settingsProvider.isDailyReminderEnabled,
                onChanged: (value) async {
                  await settingsProvider.setDailyReminder(value);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          value
                              ? 'Daily reminder enabled at 11:00 AM'
                              : 'Daily reminder disabled',
                        ),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  }
                },
              ),
            ),
            if (settingsProvider.isDailyReminderEnabled)
              Padding(
                padding: const EdgeInsets.fromLTRB(72, 0, 16, 16),
                child: Row(
                  children: [
                    Icon(
                      Icons.access_time_rounded,
                      size: 16,
                      color: theme.colorScheme.primary.withValues(alpha: 0.6),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Scheduled at 11:00 AM daily',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.primary.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildAboutSection(ThemeData theme) {
    return Column(
      children: [
        ListTile(
          leading: Icon(
            Icons.info_outline_rounded,
            color: theme.colorScheme.secondary,
          ),
          title: const Text('App Version'),
          subtitle: const Text('1.0.0'),
        ),
        ListTile(
          leading: Icon(
            Icons.restaurant_rounded,
            color: theme.colorScheme.secondary,
          ),
          title: const Text('Restaurant App'),
          subtitle: const Text('Find the best restaurants near you'),
        ),
      ],
    );
  }
}
