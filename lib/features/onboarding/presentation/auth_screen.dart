import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_providers.dart';
import '../../../app/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/demo_badge.dart';
import '../../../shared/widgets/tijori_logo.dart';

/// `[00.1 Auth]` Phone & Demo OTP sign-in screen.
/// Returning owners with a registered store go straight to `/counter`.
class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _phoneCtrl = TextEditingController(text: '9876543210');
  final _otpCtrl = TextEditingController(text: '4821');
  bool _otpSent = false;
  bool _verifying = false;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  Future<void> _verifyAndRoute() async {
    if (_verifying) return;
    setState(() => _verifying = true);
    try {
      final repo = ref.read(shopRepositoryProvider);
      final digits = _phoneCtrl.text.trim();
      await repo.signIn(phone: '+91 $digits');
      final stores = await repo.getStores();
      if (!mounted) return;
      if (stores.isEmpty) {
        context.go('/store-setup');
      } else {
        final settings = await repo.getSettings();
        if (settings?.activeStoreId == null) {
          await repo.setActiveStore(stores.first);
        }
        if (!mounted) return;
        context.go('/counter');
      }
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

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
                  DemoBadge(label: l10n.demo),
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
                        l10n.signInSubtitle,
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
                                l10n.mobileNumber,
                                style: TijoriText.labelMd(context),
                              ),
                              const SizedBox(height: TijoriSpacing.sm),
                              Row(
                                children: [
                                  Container(
                                    height: TijoriSpacing.minTouch,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: TijoriSpacing.md,
                                    ),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: TijoriColors.neutral,
                                      borderRadius: TijoriRadius.mdAll,
                                      border: Border.all(
                                        color: TijoriColors.border,
                                      ),
                                    ),
                                    child: Text(
                                      '+91',
                                      style: TijoriText.titleMd(context),
                                    ),
                                  ),
                                  const SizedBox(width: TijoriSpacing.sm),
                                  Expanded(
                                    child: TextField(
                                      controller: _phoneCtrl,
                                      keyboardType: TextInputType.phone,
                                      maxLength: 10,
                                      style: TijoriText.titleMd(context)
                                          .copyWith(
                                            fontFeatures: TijoriText.tabular,
                                          ),
                                      decoration: const InputDecoration(
                                        counterText: '',
                                        hintText: '9876543210',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: TijoriSpacing.md),
                              if (!_otpSent)
                                ElevatedButton(
                                  onPressed: () =>
                                      setState(() => _otpSent = true),
                                  child: Text(l10n.sendOtp),
                                )
                              else ...[
                                OutlinedButton(
                                  onPressed: () =>
                                      setState(() => _otpSent = true),
                                  child: Text(l10n.resendOtp),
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
                                      l10n.otpSentTo,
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
                                  maxLength: 4,
                                  textAlign: TextAlign.center,
                                  style: TijoriText.headlineSm(context)
                                      .copyWith(
                                        letterSpacing: 8,
                                        fontFeatures: TijoriText.tabular,
                                      ),
                                  decoration: const InputDecoration(
                                    counterText: '',
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: TijoriSpacing.md),
                      ElevatedButton.icon(
                        onPressed: _verifying ? null : _verifyAndRoute,
                        iconAlignment: IconAlignment.end,
                        icon: const Icon(Icons.arrow_forward_rounded),
                        label: Text(l10n.verifyAndContinue),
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
