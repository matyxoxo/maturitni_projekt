import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/theme.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/theme_mode.dart';
import '../auth/auth_controller.dart';
import '../workout/rest_notifications.dart';
import 'profile_repository.dart';

/// Nastaveni – informace o uctu a odhlaseni (uplne dole).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Log out',
      message: 'Do you really want to log out?',
      confirmLabel: 'Log out',
    );
    if (!confirmed) return;
    ref.invalidate(profileProvider);
    await ref.read(authControllerProvider.notifier).signOut();
  }

  Future<void> _deleteAccount(BuildContext context, WidgetRef ref) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete account',
      message:
          'Your account and all your workouts, routines, ranks, likes and '
          'comments will be permanently deleted. This cannot be undone.',
      confirmLabel: 'Delete',
    );
    if (!confirmed) return;
    final error = await ref
        .read(authControllerProvider.notifier)
        .deleteAccount();
    if (error != null && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userId = Supabase.instance.client.auth.currentUser?.id ?? '';
    final email = Supabase.instance.client.auth.currentUser?.email ?? '';
    final profile = ref.watch(profileProvider(userId)).value;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              children: [
                const _SectionHeader(title: 'Appearance'),
                const Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: EdgeInsets.all(14),
                    child: _ThemeModePicker(),
                  ),
                ),
                const SizedBox(height: 8),
                const _SectionHeader(title: 'Notifications'),
                Card(
                  margin: EdgeInsets.zero,
                  clipBehavior: Clip.antiAlias,
                  child: SwitchListTile(
                    secondary: const Icon(Icons.timer_outlined),
                    title: const Text('Rest timer alert'),
                    subtitle: const Text(
                      'Notify me when rest is over, even if the app is in '
                      'the background',
                    ),
                    value: ref.watch(restNotificationsEnabledProvider),
                    onChanged: (value) => ref
                        .read(restNotificationsEnabledProvider.notifier)
                        .setEnabled(value),
                  ),
                ),
                const SizedBox(height: 8),
                const _SectionHeader(title: 'Account'),
                Card(
                  margin: EdgeInsets.zero,
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      _InfoTile(
                        icon: Icons.alternate_email_rounded,
                        title: 'Username',
                        value: profile?.username ?? 'Loading...',
                        onTap: () => context.push('/profile/edit'),
                      ),
                      const Divider(height: 1),
                      _InfoTile(
                        icon: Icons.mail_outline_rounded,
                        title: 'Email',
                        value: email,
                      ),
                      const Divider(height: 1),
                      _InfoTile(
                        icon: Icons.emoji_events_outlined,
                        title: 'Standards',
                        value: profile?.sex?.label ?? 'Not set',
                      ),
                      const Divider(height: 1),
                      _InfoTile(
                        icon: Icons.calendar_month_rounded,
                        title: 'Member since',
                        value: profile == null
                            ? 'Loading...'
                            : '${profile.memberSince.day}.'
                                  '${profile.memberSince.month}.'
                                  '${profile.memberSince.year}',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _signOut(context, ref),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(50),
                        foregroundColor: AppTheme.danger,
                        backgroundColor: AppTheme.danger.withValues(
                          alpha: 0.07,
                        ),
                        side: BorderSide(
                          color: AppTheme.danger.withValues(alpha: 0.35),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: const Icon(Icons.logout_rounded, size: 19),
                      label: const Text(
                        'Log out',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  TextButton(
                    onPressed: () => _deleteAccount(context, ref),
                    style: TextButton.styleFrom(
                      foregroundColor: AppTheme.textMuted,
                    ),
                    child: const Text('Delete account'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Radek s informaci o uctu.
class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.title,
    required this.value,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      trailing: onTap == null
          ? null
          : Icon(Icons.chevron_right_rounded, color: AppTheme.textMuted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: AppTheme.accent.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, size: 19, color: AppTheme.accentBright),
      ),
      title: Text(
        title,
        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 12.5, color: AppTheme.textMuted),
        ),
      ),
    );
  }
}

/// Nadpis oddilu v nastaveni.
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: AppTheme.textMuted,
          letterSpacing: 0.9,
        ),
      ),
    );
  }
}

/// Volba vzhledu: podle systemu / svetly / tmavy.
class _ThemeModePicker extends ConsumerWidget {
  const _ThemeModePicker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<ThemeMode>(
        showSelectedIcon: false,
        segments: const [
          ButtonSegment(
            value: ThemeMode.system,
            icon: Icon(Icons.brightness_auto_rounded, size: 18),
            label: Text('System'),
          ),
          ButtonSegment(
            value: ThemeMode.light,
            icon: Icon(Icons.light_mode_rounded, size: 18),
            label: Text('Light'),
          ),
          ButtonSegment(
            value: ThemeMode.dark,
            icon: Icon(Icons.dark_mode_rounded, size: 18),
            label: Text('Dark'),
          ),
        ],
        selected: {mode},
        onSelectionChanged: (selection) =>
            ref.read(themeModeProvider.notifier).set(selection.first),
      ),
    );
  }
}
