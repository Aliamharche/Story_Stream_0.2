import 'package:material_ui/material_ui.dart';

import '../data/api_configuration.dart';
import '../widgets/app_components.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    required this.isDark,
    required this.onThemeModeChanged,
    required this.apiConfiguration,
    required this.onOpenPrivacyPolicy,
    super.key,
  });

  final bool isDark;
  final ValueChanged<bool> onThemeModeChanged;
  final ApiConfiguration apiConfiguration;
  final VoidCallback onOpenPrivacyPolicy;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late bool _isDark;
  double _narrationSpeed = 1;
  bool _autoPlay = true;
  bool _creatorNotifications = true;
  bool _autoCache = false;
  bool _wifiOnly = true;
  bool _biometricLock = false;

  @override
  void initState() {
    super.initState();
    _isDark = widget.isDark;
  }

  void _showPreviewMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        leading: IconButton(
          tooltip: 'Back to profile',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 32),
        children: [
          const DemoModeBanner(),
          const SizedBox(height: 22),
          Card(
            child: ListTile(
              leading: const Icon(Icons.privacy_tip_outlined),
              title: const Text('Privacy Policy'),
              subtitle: const Text('Read the StoryStream policy'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: widget.onOpenPrivacyPolicy,
            ),
          ),
          const SizedBox(height: 12),
          const _SettingsSectionTitle(
            icon: Icons.monetization_on_outlined,
            title: 'Monetization & creator dashboard',
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Available payout balance',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '—',
                              style: theme.textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      FilledButton(
                        onPressed: null,
                        child: const Text('Request payout'),
                      ),
                    ],
                  ),
                  const Divider(height: 25),
                  const Row(
                    children: [
                      _EarningsPreviewMetric(label: 'Gross sales'),
                      _EarningsPreviewMetric(label: 'Creator earnings'),
                      _EarningsPreviewMetric(label: 'Platform fees'),
                    ],
                  ),
                  const SizedBox(height: 13),
                  const Text(
                    'Payout method · not connected',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Payout terms, provider, balances, and fee policy must be defined by the backend.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          const _SettingsSectionTitle(
            icon: Icons.palette_outlined,
            title: 'App preferences',
          ),
          Card(
            child: SwitchListTile(
              value: _isDark,
              onChanged: (value) {
                setState(() => _isDark = value);
                widget.onThemeModeChanged(value);
              },
              title: const Text('Dark appearance'),
              subtitle: const Text('Switch between light and midnight themes'),
              secondary: const Icon(Icons.dark_mode_outlined),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 15, 16, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Default narration speed',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${_narrationSpeed.toStringAsFixed(_narrationSpeed == 1 ? 0 : 1)}×',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Slider(
                    value: _narrationSpeed,
                    min: 0.75,
                    max: 1.5,
                    divisions: 3,
                    label: '$_narrationSpeed×',
                    onChanged: (value) => setState(() {
                      _narrationSpeed = value;
                    }),
                  ),
                  const Divider(),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _autoPlay,
                    onChanged: (value) => setState(() => _autoPlay = value),
                    title: const Text('Auto-play next chapter'),
                    subtitle: const Text(
                      'Preference only; audio service is not connected',
                    ),
                  ),
                ],
              ),
            ),
          ),
          Card(
            child: SwitchListTile(
              value: _creatorNotifications,
              onChanged: (value) => setState(() {
                _creatorNotifications = value;
              }),
              title: const Text('Creator notifications'),
              subtitle: const Text('New story drops and chapter releases'),
              secondary: const Icon(Icons.notifications_none_rounded),
            ),
          ),
          const SizedBox(height: 22),
          const _SettingsSectionTitle(
            icon: Icons.cloud_download_outlined,
            title: 'Offline reading & audio cache',
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.library_books_outlined,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 11),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '0 stories available offline',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                            SizedBox(height: 3),
                            Text('No downloads are active in preview mode.'),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 13),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _showPreviewMessage(
                        'Offline sync is not connected. No download was started.',
                      ),
                      icon: const Icon(Icons.sync_rounded),
                      label: const Text('Sync now'),
                    ),
                  ),
                  const Divider(height: 22),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _autoCache,
                    onChanged: (value) => setState(() => _autoCache = value),
                    title: const Text('Background auto-cache'),
                    subtitle: const Text('Preview preference only'),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _wifiOnly,
                    onChanged: (value) => setState(() => _wifiOnly = value),
                    title: const Text('Cache on Wi-Fi only'),
                    subtitle: const Text(
                      'Applies when offline downloads exist',
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => _showPreviewMessage(
                        'There is no local story cache to clear.',
                      ),
                      child: const Text('Clear local cache'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          const _SettingsSectionTitle(
            icon: Icons.shield_outlined,
            title: 'Account & security',
          ),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  value: _biometricLock,
                  onChanged: (value) => setState(() {
                    _biometricLock = value;
                  }),
                  title: const Text('Biometric & PIN lock'),
                  subtitle: const Text(
                    'Preview preference only; no checkout is available',
                  ),
                  secondary: const Icon(Icons.fingerprint_rounded),
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  leading: const Icon(Icons.key_rounded),
                  title: const Text('Passkeys'),
                  subtitle: const Text('Account service is not available yet'),
                  trailing: const Icon(Icons.lock_outline_rounded),
                  onTap: () => _showPreviewMessage(
                    'Passkey enrollment requires a verified account backend.',
                  ),
                ),
                const Divider(height: 1, indent: 56),
                const ListTile(
                  leading: Icon(Icons.security_rounded),
                  title: Text('Security boundary'),
                  subtitle: Text(
                    'Passkeys authenticate; SQL injection prevention belongs on the server.',
                  ),
                  isThreeLine: true,
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  leading: const Icon(Icons.auto_awesome_rounded),
                  title: const Text('View welcome tour'),
                  subtitle: const Text('Preview the app overview'),
                  onTap: _showWelcomeTour,
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  leading: const Icon(Icons.manage_accounts_outlined),
                  title: const Text('Sign-in and account creation'),
                  subtitle: const Text(
                    'Unavailable until backend routes are documented',
                  ),
                  trailing: const Icon(Icons.info_outline_rounded),
                  onTap: () => _showPreviewMessage(
                    'No credentials are collected or sent by this preview.',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const _SettingsSectionTitle(
            icon: Icons.hub_outlined,
            title: 'Backend connection',
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.apiConfiguration.hasValidBaseUrl
                        ? 'Base URL configured'
                        : 'Not connected',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    widget.apiConfiguration.readinessMessage,
                    style: theme.textTheme.bodySmall?.copyWith(
                      height: 1.45,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (widget.apiConfiguration.hasValidBaseUrl) ...[
                    const SizedBox(height: 8),
                    SelectableText(
                      widget.apiConfiguration.baseUri.toString(),
                      style: theme.textTheme.labelSmall,
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          const PreviewNotice(
            message: 'Settings are held in memory for this preview and are not persisted. No notification, offline-cache, passkey, or account service is connected.',
          ),
        ],
      ),
    );
  }

  void _showWelcomeTour() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Welcome to StoryStream'),
        content: const Text(
          'Explore sample stories, preview the customizable reader, and browse the creator studio. Backend actions are not enabled in this preview.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }
}

class _SettingsSectionTitle extends StatelessWidget {
  const _SettingsSectionTitle({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        children: [
          Icon(icon, size: 19, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 9),
          Text(
            title,
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _EarningsPreviewMetric extends StatelessWidget {
  const _EarningsPreviewMetric({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('—', style: TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 3),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
