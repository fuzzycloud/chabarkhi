import 'package:material_ui/material_ui.dart';

const paperNames = ['Porcelain', 'Butter', 'Sage', 'Lavender', 'Sky', 'Peach'];
const _lightPapers = [
  Color(0xFFFFFFFF),
  Color(0xFFFFF0BB),
  Color(0xFFDFEBDD),
  Color(0xFFE9E1F5),
  Color(0xFFDEEBF8),
  Color(0xFFFFE2D0),
];
const _darkPapers = [
  Color(0xFF252B2D),
  Color(0xFF49422D),
  Color(0xFF2C4135),
  Color(0xFF3C334B),
  Color(0xFF2C3C4E),
  Color(0xFF4A372F),
];

Color paperColor(BuildContext context, int index) =>
    (Theme.of(context).brightness == Brightness.dark
    ? _darkPapers
    : _lightPapers)[index.clamp(0, paperNames.length - 1)];

Duration motionDuration(BuildContext context, [int milliseconds = 240]) =>
    MediaQuery.disableAnimationsOf(context)
    ? Duration.zero
    : Duration(milliseconds: milliseconds);

ThemeData appTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: const Color(0xFF365C49),
        brightness: brightness,
      ).copyWith(
        primary: dark ? const Color(0xFFB5D6BA) : const Color(0xFF365C49),
        onPrimary: dark ? const Color(0xFF193526) : Colors.white,
        surface: dark ? const Color(0xFF171D1F) : const Color(0xFFF7F8FA),
        onSurface: dark ? const Color(0xFFF1F0EA) : const Color(0xFF262C30),
        onSurfaceVariant: dark
            ? const Color(0xFFBAC3BC)
            : const Color(0xFF626C68),
        outlineVariant: dark
            ? const Color(0xFF3E4742)
            : const Color(0xFFDFE4E0),
      );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: 'Manrope',
  );
  return base.copyWith(
    scaffoldBackgroundColor: scheme.surface,
    pageTransitionsTheme: PageTransitionsTheme(
      builders: {
        for (final platform in TargetPlatform.values)
          platform: const _MotionAwareTransitions(),
      },
    ),
    textTheme: base.textTheme.copyWith(
      headlineLarge: TextStyle(
        fontFamily: 'Manrope',
        fontSize: 36,
        height: 1.15,
        letterSpacing: -1.4,
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
      titleLarge: TextStyle(
        fontFamily: 'Manrope',
        fontSize: 21,
        height: 1.3,
        letterSpacing: -.5,
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
      titleMedium: TextStyle(
        fontFamily: 'Manrope',
        fontSize: 17,
        height: 1.35,
        fontWeight: FontWeight.w700,
        letterSpacing: -.3,
        color: scheme.onSurface,
      ),
      bodyMedium: TextStyle(
        fontFamily: 'Manrope',
        fontSize: 14,
        height: 1.55,
        color: scheme.onSurface,
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        minimumSize: const Size(48, 48),
        foregroundColor: scheme.onSurfaceVariant,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 52),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    inputDecorationTheme: const InputDecorationTheme(border: InputBorder.none),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surface,
      indicatorColor: dark ? const Color(0xFF314A3C) : const Color(0xFFDFEBDD),
      labelTextStyle: WidgetStatePropertyAll(
        TextStyle(
          fontFamily: 'Manrope',
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
      ),
    ),
  );
}

class _MotionAwareTransitions extends PageTransitionsBuilder {
  const _MotionAwareTransitions();
  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return const PageTransitionsTheme().buildTransitions(
      route,
      context,
      animation,
      secondaryAnimation,
      child,
    );
  }
}
