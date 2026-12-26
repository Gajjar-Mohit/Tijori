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

/// `[00.1 Auth]` Email + Password sign-in / sign-up backed by Supabase Auth.
/// Returning owners with a registered store go straight to `/counter`.
/// Offline demo bypass is only shown when cloud keys are absent in non-release builds.
class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();
  bool _isSignUp = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _busy = false;
  String? _error;
  String? _info;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    if (_isSignUp && _passwordCtrl.text != _confirmPasswordCtrl.text) {
      setState(() => _error = 'Passwords do not match.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _info = null;
    });
    try {
      final auth = ref.read(authControllerProvider);
      if (_isSignUp) {
        final res = await auth.signUpWithPassword(
          email: _emailCtrl.text,
          password: _passwordCtrl.text,
          ownerName: _nameCtrl.text,
        );
        if (res.needsEmailConfirmation) {
          if (!mounted) return;
          setState(() {
            _info = 'Account created! Please confirm your email link (or turn off "Confirm email" in Supabase Auth settings), then tap Sign in.';
            _isSignUp = false;
          });
          return;
        }
      } else {
        await auth.signInWithPassword(
          email: _emailCtrl.text,
          password: _passwordCtrl.text,
        );
      }
      // Restore cloud stores & bills before routing so returning owners go
      // straight to their home counter on a fresh phone.
      await ref.read(syncServiceProvider).syncNow();
      await _routeAfterSignIn();
    } catch (e) {
      if (!mounted) return;
      setState(
        () => _error = e.toString().replaceFirst(RegExp(r'^[A-Za-z]+:\s*'), ''),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _forgotPassword() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
      _info = null;
    });
    try {
      await ref.read(authControllerProvider).sendPasswordReset(_emailCtrl.text);
      if (!mounted) return;
      setState(() => _info = 'Password reset link sent. Check your inbox.');
    } catch (e) {
      if (!mounted) return;
      setState(
        () => _error = e.toString().replaceFirst(RegExp(r'^[A-Za-z]+:\s*'), ''),
      );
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
                        _isSignUp ? 'Create account' : l10n.signInTitle,
                        style: TijoriText.headline(context),
                      ),
                      const SizedBox(height: TijoriSpacing.sm),
                      Text(
                        cloudConfigured
                            ? (_isSignUp
                                  ? 'Set up your Tijori account to back up all your stores securely.'
                                  : 'Sign in with your email and password to sync your shop data.')
                            : (SupabaseConfig.unavailableReason ??
                                  'Cloud keys are not set in this build. Use offline demo mode for local testing.'),
                        style: TijoriText.body(context)
                            .copyWith(color: TijoriColors.muted),
                      ),
                      const SizedBox(height: TijoriSpacing.lg),

                      if (cloudConfigured) ...[
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: TijoriColors.neutral,
                            borderRadius: TijoriRadius.fullAll,
                            border: Border.all(color: TijoriColors.hairline),
                          ),
                          child: Row(
                            children: [
                              for (final tab in const [
                                (false, 'Sign in'),
                                (true, 'Create account'),
                              ])
                                Expanded(
                                  child: InkWell(
                                    borderRadius: TijoriRadius.fullAll,
                                    onTap: _busy
                                        ? null
                                        : () => setState(() {
                                            _isSignUp = tab.$1;
                                            _error = null;
                                            _info = null;
                                          }),
                                    child: AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 180,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _isSignUp == tab.$1
                                            ? TijoriColors.primary
                                            : Colors.transparent,
                                        borderRadius: TijoriRadius.fullAll,
                                      ),
                                      child: Text(
                                        tab.$2,
                                        textAlign: TextAlign.center,
                                        style: TijoriText.labelMd(context)
                                            .copyWith(
                                              color: _isSignUp == tab.$1
                                                  ? TijoriColors.surface
                                                  : TijoriColors.primary,
                                            ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: TijoriSpacing.md),
                      ],

                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(TijoriSpacing.md),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (cloudConfigured && _isSignUp) ...[
                                TextField(
                                  controller: _nameCtrl,
                                  textInputAction: TextInputAction.next,
                                  enabled: !_busy,
                                  decoration: const InputDecoration(
                                    labelText: 'Your name (optional)',
                                    prefixIcon: Icon(
                                      Icons.person_outline_rounded,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: TijoriSpacing.sm),
                              ],
                              TextField(
                                controller: _emailCtrl,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: cloudConfigured
                                    ? TextInputAction.next
                                    : TextInputAction.done,
                                autocorrect: false,
                                enabled: !_busy,
                                onChanged: (_) {
                                  if (_error != null) {
                                    setState(() => _error = null);
                                  }
                                },
                                decoration: const InputDecoration(
                                  labelText: 'Email address',
                                  prefixIcon: Icon(Icons.mail_outline_rounded),
                                  hintText: 'owner@yourshop.com',
                                ),
                              ),
                              if (cloudConfigured) ...[
                                const SizedBox(height: TijoriSpacing.sm),
                                TextField(
                                  controller: _passwordCtrl,
                                  obscureText: _obscurePassword,
                                  textInputAction: _isSignUp
                                      ? TextInputAction.next
                                      : TextInputAction.done,
                                  autocorrect: false,
                                  enableSuggestions: false,
                                  enabled: !_busy,
                                  onChanged: (_) {
                                    if (_error != null) {
                                      setState(() => _error = null);
                                    }
                                  },
                                  onSubmitted: (_) {
                                    if (!_isSignUp) _submit();
                                  },
                                  decoration: InputDecoration(
                                    labelText: 'Password',
                                    prefixIcon: const Icon(
                                      Icons.lock_outline_rounded,
                                    ),
                                    helperText: _isSignUp
                                        ? 'At least 6 characters'
                                        : null,
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _obscurePassword
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                      ),
                                      onPressed: () => setState(
                                        () => _obscurePassword =
                                            !_obscurePassword,
                                      ),
                                    ),
                                  ),
                                ),
                                if (_isSignUp) ...[
                                  const SizedBox(height: TijoriSpacing.sm),
                                  TextField(
                                    controller: _confirmPasswordCtrl,
                                    obscureText: _obscureConfirmPassword,
                                    textInputAction: TextInputAction.done,
                                    autocorrect: false,
                                    enableSuggestions: false,
                                    enabled: !_busy,
                                    onChanged: (_) {
                                      if (_error != null) {
                                        setState(() => _error = null);
                                      }
                                    },
                                    onSubmitted: (_) => _submit(),
                                    decoration: InputDecoration(
                                      labelText: 'Confirm password',
                                      prefixIcon: const Icon(
                                        Icons.lock_outline_rounded,
                                      ),
                                      suffixIcon: IconButton(
                                        icon: Icon(
                                          _obscureConfirmPassword
                                              ? Icons.visibility_outlined
                                              : Icons.visibility_off_outlined,
                                        ),
                                        onPressed: () => setState(
                                          () => _obscureConfirmPassword =
                                              !_obscureConfirmPassword,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                                if (!_isSignUp)
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton(
                                      onPressed: _busy ? null : _forgotPassword,
                                      child: const Text('Forgot password?'),
                                    ),
                                  ),
                              ],
                              if (_info != null) ...[
                                const SizedBox(height: TijoriSpacing.sm),
                                Text(
                                  _info!,
                                  style: TijoriText.labelMd(context)
                                      .copyWith(color: TijoriColors.success),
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
                      if (cloudConfigured)
                        ElevatedButton.icon(
                          onPressed: _busy ? null : _submit,
                          iconAlignment: IconAlignment.end,
                          icon: const Icon(Icons.arrow_forward_rounded),
                          label: Text(
                            _busy
                                ? 'Please wait...'
                                : (_isSignUp ? 'Create account' : 'Sign in'),
                          ),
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
