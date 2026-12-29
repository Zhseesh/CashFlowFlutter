import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart' 
    hide GlobalMaterialLocalizations, GlobalCupertinoLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'data/cashflow_repository.dart';
import 'l10n/app_localizations.dart';
import 'screens/splash_gate.dart';
import 'services/self_update_service.dart';
import 'theme/neo_theme.dart';
import 'utils/app_state.dart';
import 'utils/theme_manager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);
  await initializeDateFormatting('en_US', null);
  
  await ThemeManager.load();
  await SelfUpdateService().cleanupApk();

  final repo = CashFlowRepository();
  final wallets = await repo.getWallets();
  if (wallets.isNotEmpty) {
    AppState.activeWallet.value = wallets.first;
  }
  await repo.getCategories(forceRefresh: true);

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarContrastEnforced: false,
  ));
  
  runApp(const CashFlowApp());
}

class _UnfocusOnPushObserver extends NavigatorObserver {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    // Android back yang menutup keyboard hanya menyembunyikan IME tanpa
    // melepas fokus TextField. Tanpa unfocus, keyboard akan muncul lagi saat
    // kembali dari layar yang dibuka setelahnya.
    FocusManager.instance.primaryFocus?.unfocus();
  }
}

class CashFlowApp extends StatelessWidget {
  const CashFlowApp({super.key});

  static final NavigatorObserver _unfocusOnPushObserver =
      _UnfocusOnPushObserver();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeManager.themeMode,
      builder: (context, mode, _) {
        return ValueListenableBuilder<Locale>(
          valueListenable: ThemeManager.locale,
          builder: (context, locale, _) {
            return MaterialApp(
              title: 'Cash Flow',
              debugShowCheckedModeBanner: false,
              theme: buildNeoTheme(brightness: Brightness.light),
              darkTheme: buildNeoTheme(brightness: Brightness.dark),
              themeMode: mode,
              locale: locale,
              localizationsDelegates: [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: const [Locale('id'), Locale('en')],
              navigatorObservers: [_unfocusOnPushObserver],
              home: const SplashGate(),
            );
          }
        );
      }
    );
  }
}