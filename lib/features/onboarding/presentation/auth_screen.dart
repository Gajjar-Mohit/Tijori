import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_providers.dart';
import '../../../app/theme.dart';
import '../../../core/config/supabase_config.dart';
import '../../../data/sync/sync_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/demo_badge.dart';
import '../../../shared/widgets/tijori_logo.dart';
import '../application/auth_controller.dart';

/// `[00.1 Auth]` Email OTP sign-in backed by Supabase Auth.
/// Returning owners with a registered store go straight to `/counter`.
/// Offline demo bypass is only shown when cloud keys are absent in non-release builds.
class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _emailCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();
  bool _otpSent = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authControllerProvider).sendEmailOtp(_emailCtrl.text);
      if (!mounted) return;
      setState(() => _otpSent = true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _verifyOtp() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(authControllerProvider)
          .verifyEmailOtp(email: _emailCtrl.text, token: _otpCtrl.text);
      // Restore cloud stores & bills before routing so returning users go
      // straight to their home counter on a fresh phone.
      await ref.read(syncServiceProvider).syncNow();
      await _routeAfterSignIn();
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _continueOfflineDemo() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(authControllerProvider)
          .continueOfflineDemo(email: _emailCtrl.text);
      await _routeAfterSignIn();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _routeAfterSignIn() async {
    final repo = ref.read(shopRepositoryProvider);
    final stores = await repo.getStores();
    if (!mounted) return;
    if (stores.isEmpty) {
      context.go('/store-setup');
      return;
    }
    final settings = await repo.getSettings();
    if (settings?.activeStoreId == null || settings!.activeStoreId!.isEmpty) {
      await repo.setActiveStore(stores.first);
    }
    if (!mounted) return;
    context.go('/counter');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final auth = ref.watch(authControllerProvider);
    final cloudConfigured = auth.isCloudConfigured;
    final allowOfflineDemo = !cloudConfigured && !kReleaseMode;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(TijoriSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton.outlined(
                    onPressed: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/first-run');
                      }
                    },
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  const TijoriLogo(size: 36, showWordmark: true),
                  if (!cloudConfigured)
                    DemoBadge(label: l10n.demo)
                  else
                    const SizedBox(width: 48),
                ],
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    vertical: TijoriSpacing.lg,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.signInTitle,
                        style: TijoriText.headline(context),
                      ),
                      const SizedBox(height: TijoriSpacing.sm),
                      Text(
                        cloudConfigured
                            ? 'Enter your email to get a one-time sign-in code. Your shop data stays backed up securely.'
                            : (SupabaseConfig.unavailableReason ??
                                  'Cloud keys are not set in this build. Use offline demo mode for local testing.'),
                        style: TijoriText.body(context)
                            .copyWith(color: TijoriColors.muted),
                      ),
                      const SizedBox(height: TijoriSpacing.lg),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(TijoriSpacing.md),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Email address',
                                style: TijoriText.labelMd(context),
                              ),
                              const SizedBox(height: TijoriSpacing.sm),
                              TextField(
                                controller: _emailCtrl,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: _otpSent
                                    ? TextInputAction.next
                                    : TextInputAction.done,
                                autocorrect: false,
                                enabled: !_busy && !_otpSent,
                                onChanged: (_) {
                                  if (_error != null) {
                                    setState(() => _error = null);
                                  }
                                },
                                onSubmitted: (_) {
                                  if (cloudConfigured && !_otpSent && !_busy) {
                                    _sendOtp();
                                  }
                                },
                                decoration: const InputDecoration(
                                  prefixIcon: Icon(Icons.mail_outline_rounded),
                                  hintText: 'owner@yourshop.com',
                                ),
                              ),
                              const SizedBox(height: TijoriSpacing.md),
                              if (cloudConfigured && !_otpSent)
                                ElevatedButton(
                                  onPressed: _busy ? null : _sendOtp,
                                  child: Text(
                                    _busy ? 'Sending...' : l10n.sendOtp,
                                  ),
                                ),
                              if (cloudConfigured && _otpSent) ...[
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: _busy ? null : _sendOtp,
                                        child: Text(l10n.resendOtp),
                                      ),
                                    ),
                                    const SizedBox(width: TijoriSpacing.sm),
                                    TextButton(
                                      onPressed: _busy
                                          ? null
                                          : () => setState(() {
                                              _otpSent = false;
                                              _otpCtrl.clear();
                                              _error = null;
                                            }),
                                      child: const Text('Change email'),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: TijoriSpacing.md),
                                const Divider(
                                  height: 1,
                                  color: TijoriColors.hairline,
                                ),
                                const SizedBox(height: TijoriSpacing.md),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      l10n.enterOtp,
                                      style: TijoriText.labelMd(context),
                                    ),
                                    Text(
                                      'Check inbox',
                                      style: TijoriText.labelSm(
                                        context,
                                      ).copyWith(color: TijoriColors.success),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: TijoriSpacing.sm),
                                TextField(
                                  controller: _otpCtrl,
                                  keyboardType: TextInputType.number,
                                  textInputAction: TextInputAction.done,
                                  maxLength: 8,
                                  textAlign: TextAlign.center,
                                  onChanged: (_) {
                                    if (_error != null) {
                                      setState(() => _error = null);
                                    }
                                  },
                                  onSubmitted: (_) {
                                    if (!_busy) _verifyOtp();
                                  },
                                  style: TijoriText.headlineSm(context)
                                      .copyWith(
                                        letterSpacing: 6,
                                        fontFeatures: TijoriText.tabular,
                                      ),
                                  decoration: const InputDecoration(
                                    counterText: '',
                                    hintText: '123456',
                                  ),
                                ),
                              ],
                              if (_error != null) ...[
                                const SizedBox(height: TijoriSpacing.sm),
                                Text(
                                  _error!,
                                  style: TijoriText.labelMd(context)
                                      .copyWith(color: TijoriColors.danger),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: TijoriSpacing.md),
                      if (cloudConfigured && _otpSent)
                        ElevatedButton.icon(
                          onPressed: _busy ? null : _verifyOtp,
                          iconAlignment: IconAlignment.end,
                          icon: const Icon(Icons.arrow_forward_rounded),
                          label: Text(l10n.verifyAndContinue),
                        ),
                      if (allowOfflineDemo)
                        ElevatedButton.icon(
                          onPressed: _busy ? null : _continueOfflineDemo,
                          iconAlignment: IconAlignment.end,
                          icon: const Icon(Icons.arrow_forward_rounded),
                          label: const Text('Continue offline (demo)'),
                        ),
                    ],
                  ),
                ),
              ),
              Text(
                l10n.privacyFooter,
                textAlign: TextAlign.center,
                style: TijoriText.labelSm(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
