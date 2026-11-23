import 'package:flutter/foundation.dart' show kDebugMode, kProfileMode;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemNavigator;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:marionette_flutter/marionette_flutter.dart';
import 'package:path_provider/path_provider.dart';

import 'core_feat/core_feat.dart';
import 'features/features.dart';

/// Top level global
/// only for ios and macos
bool _zeroOffsetPointerGuardInstalled = false;

void _installZeroOffsetPointerGuard() {
  if (_zeroOffsetPointerGuardInstalled) return;
  GestureBinding.instance.pointerRouter.addGlobalRoute(
    _absorbZeroOffsetPointerEvent,
  );
  _zeroOffsetPointerGuardInstalled = true;
}

void _absorbZeroOffsetPointerEvent(PointerEvent event) {
  if (event.position == Offset.zero) {
    GestureBinding.instance.cancelPointer(event.pointer);
  }
}

Future<void> main() async {
  // Initialize Marionette only in debug mode
  if (kDebugMode) {
    MarionetteBinding.ensureInitialized();
  } else {
    /// Ensure Initialized
    WidgetsFlutterBinding.ensureInitialized();
  }

  /// Setup Env
  await Env.init();

  /// Data source: mock (assets/mock) or real API - see [ServerAccess]
  ServerAccess.logMode();

  /// Wire the generic dio_http layer's base URL, the encryption helper's
  /// password, and the socket helper's URL/auth to this app's own
  /// environment/flavor config - must run before InjectionsCore.setupAll()
  /// below, which triggers Dio's lazy client construction.
  DioHttp3.baseUrlProvider = () => ConfigServer.combinedBaseUrl;
  CryptoHelper.passwordProvider = () => Env.sharedPreferencesPassword;
  StreamSocket.urlProvider = () =>
      Env.flavor == Flavor.staging ? Env.urlStag : Env.urlProd;
  StreamSocket.authProvider = () =>
      Env.flavor == Flavor.staging ? Env.authStag : Env.authProd;

  /// Setup Easy Localization
  await EasyLocalization.ensureInitialized();

  /// Only enable error message from Easy Localization
  EasyLocalization.logger.enableLevels = [.error];

  /// for Zero Offset Pointer Event Guard
  /// Only for iOS and MacOS
  if (SyncUI.isIOS || SyncUI.isMacOs) _installZeroOffsetPointerGuard();

  /// Setup Hydrated Storage
  HydratedBloc.storage = await HydratedStorage.build(
    storageDirectory: AppPlatform.instance.isWeb
        ? HydratedStorageDirectory.web
        : HydratedStorageDirectory(
            (await getApplicationDocumentsDirectory()).path,
          ),
  );

  /// Register Font
  FontHelper.registerLicense();

  /// Setup Injections Core-1
  await InjectionsCore.setupAll();

  /// Dark on a fresh install + keep the Light/Dark choice across restarts
  MyBossTheme.setupDefaultDark();

  /// Mock data source - added after the core logger/retry interceptors so
  /// requests and mock responses are still logged. Never on live/release.
  if (ServerAccess.canMock) {
    DioHttp3.shared.request.interceptors.add(MockServerInterceptor());
  }

  /// Setup Injections Features-2
  await InjectionFeatures.setupAll();

  /// Switched mock <-> api since the last run: the stored token belongs to
  /// the other source (401 on the server) - start as a fresh guest.
  if (await ServerAccess.syncSession()) {
    getIt<ProfileBloc>().add(const ProfileEvent.reset());
    getIt<AccountBloc>().add(const AccountEvent.reset());
  }

  // Set the global observer before running the app
  // if (AppSetting.isWatchBloc) Bloc.observer = SimpleBlocObserver();

  /// Run App
  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('id')],
      path: 'assets/translations',
      // Indonesian until the user picks a language (saved by EasyLocalization);
      // without it a fresh install follows the device language.
      startLocale: const Locale('id'),
      fallbackLocale: const Locale('id'),
      useOnlyLangCode: true,
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: BlocProviderInjectors.all,
      child: BlocConsumer<ThemeBloc, ThemeState>(
        /// Switch the palette and mark the tree dirty in the same frame the
        /// theme changes, so nothing is rendered with mixed colors.
        listenWhen: (previous, current) =>
            _brightness(previous.themeMode) != _brightness(current.themeMode),
        listener: (context, state) {
          if (MyBossColors.apply(_brightness(state.themeMode))) {
            MyBossTheme.rebuildAll();
          }
        },
        builder: (context, state) {
          /// API locale follows the app language (`/en/...` <-> `/id/...`).
          ConfigServer.syncLocale(context.locale.languageCode);

          PrintHelper.printState(
            "__theme app: ${state.themeMode} - lang: ${context.locale} --> ${ConfigServer.locale}",
          );

          /// Initial palette (e.g. a saved Light mode on app start).
          if (MyBossColors.apply(_brightness(state.themeMode))) {
            WidgetsBinding.instance.addPostFrameCallback(
              (_) => MyBossTheme.rebuildAll(),
            );
          }

          return MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaleFactor: 1),
            child: MaterialApp.router(
              title: 'MyBoss',
              debugShowCheckedModeBanner: false,
              showPerformanceOverlay: kProfileMode ? false : false,
              theme: MyBossTheme.light,
              darkTheme: MyBossTheme.dark,
              themeMode: state.themeMode,
              // Static MyBoss colors switch at once - animating the Material
              // theme would show a half-way mix.
              themeAnimationDuration: Duration.zero,
              routerConfig: GoRouterSingleton.shared.routers,
              // Every route sits in a ShellRoute navigator, so the root
              // navigator never sees MainPage's PopScope. Closing any route
              // on the root navigator (exit dialog, sheet, flushbar) made it
              // report "can't handle back" to Android (predictive back,
              // API 33+), and the next back press closed the app with no
              // dialog. Keep back always in Flutter: PopScope decides, and
              // when nothing can pop, WidgetsBinding calls SystemNavigator.pop.
              onNavigationNotification: (_) {
                SystemNavigator.setFrameworkHandlesBack(true);
                return true;
              },
              localizationsDelegates: context.localizationDelegates,
              supportedLocales: context.supportedLocales,
              locale: context.locale,
              // Below Localizations: rebuilds every page once the new
              // language is loaded (`.tr()` alone does not subscribe).
              // Server texts (voucher titles, terms) are fetched again in
              // the new language too.
              builder: (context, child) => LocaleRebuilder(
                onChanged: LocaleFlow.reloadServerTexts,
                child: child ?? const SizedBox.shrink(),
              ),
            ),
          );
        },
      ),
    );
  }

  /// Dark is the default; `system` follows the device.
  static Brightness _brightness(ThemeMode mode) => switch (mode) {
    ThemeMode.light => Brightness.light,
    ThemeMode.dark => Brightness.dark,
    ThemeMode.system =>
      WidgetsBinding.instance.platformDispatcher.platformBrightness,
  };
}

/// Custom [BlocObserver] which observes all bloc and cubit instances.
class SimpleBlocObserver extends BlocObserver {
  @override
  void onError(BlocBase bloc, Object error, StackTrace stackTrace) {
    super.onError(bloc, error, stackTrace);
    PrintHelper.printState('BlocObserver onError: $error');
  }

  @override
  void onChange(BlocBase bloc, Change change) {
    super.onChange(bloc, change);
    PrintHelper.printState(
      '>>> ${bloc.runtimeType} onChange ==== CURRENT:${change.currentState} \nNEXT:${change.nextState}',
    );
  }
}
