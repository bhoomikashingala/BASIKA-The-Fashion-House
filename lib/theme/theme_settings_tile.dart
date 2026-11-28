
import 'package:flutter/material.dart';

import 'theme_provider.dart';

class ThemeSettingsTile extends StatelessWidget {
  final ThemeProvider themeProvider;

  ThemeSettingsTile({
    super.key,
    ThemeProvider? themeProvider,
  }) : themeProvider = themeProvider ?? appThemeProvider;

  String get _currentThemeName {
    switch (themeProvider.themeMode) {
      case ThemeMode.system:
        return 'System Default';
      case ThemeMode.light:
        return 'Light Theme';
      case ThemeMode.dark:
        return 'Dark Theme';
    }
  }

  Future<void> _showThemeDialog(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AnimatedBuilder(
          animation: themeProvider,
          builder: (context, _) {
            return AlertDialog(
              title: const Text('Choose Appearance'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _themeOption(
                    context: dialogContext,
                    title: 'System Default',
                    subtitle: 'Follow your device settings',
                    icon: Icons.settings_brightness_outlined,
                    mode: ThemeMode.system,
                  ),
                  _themeOption(
                    context: dialogContext,
                    title: 'Light Theme',
                    subtitle: 'Elegant cream and white',
                    icon: Icons.light_mode_outlined,
                    mode: ThemeMode.light,
                  ),
                  _themeOption(
                    context: dialogContext,
                    title: 'Dark Theme',
                    subtitle: 'Luxury black and gold',
                    icon: Icons.dark_mode_outlined,
                    mode: ThemeMode.dark,
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _themeOption({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required ThemeMode mode,
  }) {
    final selected = themeProvider.themeMode == mode;
    final colorScheme = Theme.of(context).colorScheme;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        icon,
        color: selected
            ? colorScheme.primary
            : colorScheme.onSurfaceVariant,
      ),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: selected
          ? Icon(Icons.check_circle, color: colorScheme.primary)
          : null,
      onTap: () async {
        await themeProvider.setThemeMode(mode);

        if (context.mounted) {
          Navigator.pop(context);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.palette_outlined),
      title: const Text('Appearance'),
      subtitle: Text(_currentThemeName),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => _showThemeDialog(context),
    );
  }
}
