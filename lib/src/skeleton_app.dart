import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:nested/nested.dart';
import 'package:skeleton_core/skeleton_core.dart';

// export FontAwesomeicons and Fa
export 'package:font_awesome_flutter/font_awesome_flutter.dart';

/// A generic app launcher for skeleton_core-based apps.
///
/// Encapsulates all common boilerplate:
/// - `SettingBloc`, `AppVersionBloc`, `TourBloc`, `MenuBloc`, `UserBloc` providers
/// - GestureDetector for keyboard unfocusing
/// - `SettingBloc` loading screen
/// - `MaterialApp` with localization, theme, themeMode
/// - Home screen wrapping: decoration → tour → update checker → menu nav
///
/// Example usage:
/// ```dart
/// void main() async {
///   final app = SkeletonApp(
///     title: 'MyApp',
///     localizationsDelegates: [AppLocalizations.delegate],
///     supportedLocales: AppLocalizations.supportedLocales,
///     themeBuilder: (context, state) => ThemeData(...),
///     menuNavBuilder: (context) => const MenuNav(),
///     appBlocProviders: [
///       BlocProvider(create: (ctx) => MyBloc()),
///     ],
///   );
///   await app.launch();
/// }
/// ```
///
/// Theming: pass [themeBuilder], or omit it and [SkeletonApp] falls back to
/// a bare, unstyled `ThemeData()` rather than forcing any particular look.
class SkeletonApp {
  /// The app title shown in the task switcher.
  final String title;

  /// Localization delegates (app-specific + framework).
  /// `CoreLocalizations.delegate` and `GlobalMaterial/Widgets/Cupertino`
  /// are automatically included.
  final List<LocalizationsDelegate<dynamic>> localizationsDelegates;

  /// Supported locales for the app.
  final List<Locale> supportedLocales;

  /// Optional: builds the app's theme based on the current [SettingState].
  /// When not supplied, [SkeletonApp] falls back to a bare, unstyled
  /// `ThemeData()` rather than forcing any particular look.
  final ThemeData Function(BuildContext context, SettingState state)?
      themeBuilder;

  /// Builds the main navigation widget (e.g. `MenuNav`).
  final Widget Function(BuildContext context) menuNavBuilder;

  /// Optional: wraps the home screen in a tour overlay.
  /// Receives the child widget to wrap.
  final Widget Function(BuildContext context, Widget child)? tourWrapperBuilder;

  /// Extra text scale on large screens (shortest side >= 600, i.e. tablets
  /// and unfolded foldables), on top of the user's system text size. Phone
  /// layouts on a tablet otherwise read as tiny. Applied to every route and
  /// dialog. 1.0 (default) leaves all text as-is.
  final double largeScreenTextScale;

  /// Optional: computes an additional text-scale multiplier from the
  /// current [SettingState] (e.g. an in-app font-size preference), applied
  /// on top of [largeScreenTextScale] and the user's system text size.
  /// Evaluated on every [SettingBloc] rebuild, so it stays in sync with a
  /// live setting (such as a Settings-screen slider) without an app
  /// restart. Applied to every route and dialog, same as
  /// [largeScreenTextScale]. Returning 1.0 leaves text as-is.
  final double Function(BuildContext context, SettingState state)?
      textScaleBuilder;

  /// Optional: wraps the home screen in an update-checker.
  /// Receives the child widget to wrap.
  final Widget Function(BuildContext context, Widget child)?
      updateCheckerBuilder;

  /// Optional: additional bloc providers for the app.
  /// These are placed at the root level **after** core blocs, so their
  /// `create` callbacks can use `context.read<SettingBloc>()` etc.
  /// They are accessible from ALL routes and navigators.
  final List<SingleChildWidget>? appBlocProviders;

  /// Optional: async initialization (Firebase, dotenv, ads, etc.).
  /// Called before `runApp()`.
  final Future<void> Function()? onInit;

  /// Whether to show debug banner.
  final bool debugShowCheckedModeBanner;

  /// Optional: override the initial menu state.
  /// Defaults to `Menu()` (show the main menu). Pass `Play()` or
  /// `InstantStart()` to skip straight into the game screen on launch.
  final MenuState? initialMenuState;

  /// Optional: configures a default visual style for all [CustomElevatedButton]
  /// widgets in the app.  When set, every button adopts this renderer unless
  /// a per-widget `buttonRenderer` override is provided.
  ///
  /// Example:
  /// ```dart
  /// SkeletonApp(
  ///   buttonTheme: CustomButtonThemeData(
  ///     buttonRenderer: (ctx, br, bg, darker, pressed) => myPainter(),
  ///   ),
  ///   ...
  /// )
  /// ```
  final CustomButtonThemeData? buttonTheme;

  const SkeletonApp({
    required this.title,
    required this.localizationsDelegates,
    required this.supportedLocales,
    this.themeBuilder,
    required this.menuNavBuilder,
    this.tourWrapperBuilder,
    this.largeScreenTextScale = 1.0,
    this.textScaleBuilder,
    this.updateCheckerBuilder,
    this.appBlocProviders,
    this.onInit,
    this.initialMenuState,
    this.buttonTheme,
    this.debugShowCheckedModeBanner = false,
  });

  /// Initializes services and runs the app.
  Future<void> launch() async {
    WidgetsFlutterBinding.ensureInitialized();

    if (onInit != null) {
      await onInit!();
    }

    runApp(_SkeletonAppWidget(config: this));
  }

  /// Merges the user-provided delegates with the core framework delegates.
  List<LocalizationsDelegate<dynamic>> get _allDelegates => [
        ...localizationsDelegates,
        CoreLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ];
}

/// Internal widget that builds the full app tree.
class _SkeletonAppWidget extends StatelessWidget {
  final SkeletonApp config;

  const _SkeletonAppWidget({required this.config});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // AudioBloc must be created first so SettingBloc can reference it
        BlocProvider(create: (_) => AudioBloc()),
        // Core blocs
        BlocProvider(
          create: (ctx) => SettingBloc(audioBloc: ctx.read<AudioBloc>()),
        ),
        BlocProvider(create: (_) => AppVersionBloc()),
        BlocProvider(create: (_) => TourBloc()),
        BlocProvider<MenuBloc>(
            create: (_) => MenuBloc(config.initialMenuState ?? Menu())),
        BlocProvider(create: (_) => UserBloc(UnAuthenticatedUser())),
        // App-specific blocs (their create callbacks can access
        // core blocs above via context.read<...>())
        if (config.appBlocProviders != null) ...config.appBlocProviders!,
      ],
      child: GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: BlocBuilder<SettingBloc, SettingState>(
          builder: (context, state) {
            if (state.isLoading) {
              return const LoadingWidget();
            }

            return MaterialApp(
              debugShowCheckedModeBanner: config.debugShowCheckedModeBanner,
              title: config.title,
              localizationsDelegates: config._allDelegates,
              locale: Locale(state.locale),
              supportedLocales: config.supportedLocales,
              theme: config.themeBuilder?.call(context, state) ?? ThemeData(),
              themeMode: state.themeMode,
              builder: (innerContext, child) {
                Widget app = child!;
                final mq = MediaQuery.of(innerContext);
                var scale = 1.0;
                if (config.largeScreenTextScale != 1.0 &&
                    mq.size.shortestSide >= 600) {
                  scale *= config.largeScreenTextScale;
                }
                if (config.textScaleBuilder != null) {
                  scale *= config.textScaleBuilder!(innerContext, state);
                }
                if (scale != 1.0) {
                  // Keep the user's system text size and scale on top of it.
                  app = MediaQuery(
                    data: mq.copyWith(
                      textScaler: TextScaler.linear(
                          mq.textScaler.scale(14) / 14 * scale),
                    ),
                    child: app,
                  );
                }
                if (config.buttonTheme == null) return app;
                return CustomButtonTheme(
                  data: config.buttonTheme!,
                  child: app,
                );
              },
              home: _buildHome(context),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHome(BuildContext context) {
    return Builder(
      builder: (innerContext) {
        Widget content = config.menuNavBuilder(innerContext);

        if (config.updateCheckerBuilder != null) {
          content = config.updateCheckerBuilder!(innerContext, content);
        }

        if (config.tourWrapperBuilder != null) {
          content = config.tourWrapperBuilder!(innerContext, content);
        }

        return Container(
          decoration: LayoutConfig(innerContext).gradientDecoration,
          child: content,
        );
      },
    );
  }
}
