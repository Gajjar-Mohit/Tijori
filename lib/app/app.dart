import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/l10n/supported_languages.dart';
import '../data/sync/sync_service.dart';
import '../features/onboarding/application/auth_controller.dart';
import '../l10n/app_localizations.dart';
import 'app_providers.dart';
import 'router.dart';
import 'theme.dart';

class TijoriApp extends ConsumerStatefulWidget {
  const TijoriApp({super.key, this.useGoogleFonts = true});

  final bool useGoogleFonts;

  @override
  ConsumerState<TijoriApp> createState() => _TijoriAppState();
}

class _TijoriAppState extends ConsumerState<TijoriApp>
    with WidgetsBindingObserver {
  Timer? _syncDebounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Restore active session & run a non-blocking sync on launch.
    unawaited(_syncInBackground());
  }

  @override
  void dispose() {
    _syncDebounce?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_syncInBackground());
    }
  }

  void _scheduleAutoSync() {
    _syncDebounce?.cancel();
    _syncDebounce = Timer(const Duration(seconds: 1), () {
      if (!mounted) return;
      unawaited(_syncInBackground());
    });
  }

  Future<void> _syncInBackground() async {
    final auth = ref.read(authControllerProvider);
    if (!auth.isCloudConfigured || auth.currentUser == null) return;
    await auth.restoreSessionIfAny();
    await ref.read(syncServiceProvider).syncNow();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<int>>(pendingOutboxCountProvider, (prev, next) {
      final prevCount = prev?.value ?? 0;
      final nextCount = next.value ?? 0;
      if (nextCount > prevCount) {
        _scheduleAutoSync();
      }
    });

    final router = ref.watch(routerProvider);
    final languageCode =
        ref.watch(settingsStreamProvider).value?.languageCode ?? 'en';
    final locale = languageForCode(languageCode).locale;

    return MaterialApp.router(
      onGenerateTitle: (context) =>
          AppLocalizations.of(context)?.appTitle ?? 'Tijori',
      debugShowCheckedModeBanner: false,
      theme: buildTijoriTheme(useGoogleFonts: widget.useGoogleFonts),
      locale: locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: kSupportedLocales,
      routerConfig: router,
    );
  }
}
