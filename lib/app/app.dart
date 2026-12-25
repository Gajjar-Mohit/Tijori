import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'router.dart';
import 'theme.dart';

class TijoriApp extends ConsumerWidget {
  const TijoriApp({super.key, this.useGoogleFonts = true});

  final bool useGoogleFonts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'Tijori',
      debugShowCheckedModeBanner: false,
      theme: buildTijoriTheme(useGoogleFonts: useGoogleFonts),
      routerConfig: router,
    );
  }
}
