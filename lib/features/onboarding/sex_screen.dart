import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/theme.dart';
import '../auth/auth_controller.dart';
import '../rank/rank_model.dart';
import '../rank/rank_widgets.dart';

/// Onboarding: volba tabulky standardů (muži / ženy) pro výpočet ranků.
class SexScreen extends ConsumerStatefulWidget {
  const SexScreen({super.key});

  @override
  ConsumerState<SexScreen> createState() => _SexScreenState();
}

class _SexScreenState extends ConsumerState<SexScreen> {
  RankSex? _sex;
  bool _loading = false;
  bool _loadingProfile = true;

  @override
  void initState() {
    super.initState();
    _loadExisting();
  }

  /// Při návratu na obrazovku předvyplní, co už v profilu je.
  Future<void> _loadExisting() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      if (mounted) setState(() => _loadingProfile = false);
      return;
    }
    try {
      final row = await Supabase.instance.client
          .from('users')
          .select('sex')
          .eq('id', user.id)
          .maybeSingle();
      if (!mounted) return;
      final sex = row?['sex'] as String?;
      setState(() {
        _sex = sex == 'male'
            ? RankSex.male
            : sex == 'female'
            ? RankSex.female
            : null;
        _loadingProfile = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingProfile = false);
    }
  }

  Future<void> _save() async {
    if (_sex == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Select your standards.')));
      return;
    }
    setState(() => _loading = true);
    final error = await ref
        .read(authControllerProvider.notifier)
        .saveSex(_sex!);
    if (!mounted) return;
    setState(() => _loading = false);
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loadingProfile) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: AppTheme.accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppTheme.accent.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Icon(
                      Icons.emoji_events_outlined,
                      size: 26,
                      color: AppTheme.accentBright,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Your standards',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.8,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Standards differ for men and women, so pick the table '
                  'that applies to you.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppTheme.textMuted,
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 32),
                RankSexSelector(
                  value: _sex,
                  onChanged: (sex) => setState(() => _sex = sex),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _loading ? null : _save,
                  child: _loading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Continue'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
