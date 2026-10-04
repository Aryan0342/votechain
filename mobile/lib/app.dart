import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'core/localization/locale_controller.dart';
import 'l10n/l10n.dart';
import 'routes/app_router.dart';
import 'shared/widgets/votechain_exit_guard.dart';
import 'theme/app_theme.dart';

/// Root VoteChain application widget.
class VoteChainApp extends ConsumerWidget {
  const VoteChainApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final locale = ref.watch(localeControllerProvider).locale;
    final theme = AppTheme.darkFor(locale);
    // Dates and numbers elsewhere in the app follow the chosen language.
    Intl.defaultLocale = locale.languageCode;

    return MaterialApp.router(
      title: 'VoteChain',
      debugShowCheckedModeBanner: false,
      theme: theme,
      darkTheme: theme,
      themeMode: ThemeMode.dark,
      // Urdu switches the whole app to right-to-left automatically.
      locale: locale,
      supportedLocales: AppLanguages.supported,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
      builder: (context, child) => VoteChainExitGuard(
        router: router,
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}
