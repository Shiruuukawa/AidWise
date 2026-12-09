import 'package:material_ui/material_ui.dart';

class AppColors {
  static const red = Color(0xFFC62828);
  static const redDark = Color(0xFFC70D14);
  static const redSoft = Color(0xFFFCECEC);
  static const pink = Color(0xFFFEF0F3);
  static const surface = Color(0xFFF3F3F5);
  static const surface2 = Color(0xFFF5F5F5);
  static const text = Color(0xFF212121);
  static const textSoft = Color(0xFF666666);
  static const textMute = Color(0xFF8A8A8A);
  static const border = Color(0xFFE6E6E8);
  static const white = Color(0xFFFFFFFF);
}

const double kDesignWidth = 390;

extension ScaleX on BuildContext {
  double u(double v) {
    final w = MediaQuery.sizeOf(this).width;
    final f = (w / kDesignWidth).clamp(0.82, 1.25);
    return v * f;
  }
}

class AppPalette {
  final bool dark;
  const AppPalette(this.dark);

  Color get red => dark ? const Color(0xFFFF8888) : AppColors.red;
  Color get redDark => AppColors.redDark;
  Color get redSoft => dark ? const Color(0xFF43272C) : AppColors.redSoft;
  Color get pink => dark ? const Color(0xFF38252D) : AppColors.pink;
  Color get surface => dark ? const Color(0xFF242428) : AppColors.surface;
  Color get surface2 => dark ? const Color(0xFF2B2B30) : AppColors.surface2;
  Color get text => dark ? const Color(0xFFF3F3F4) : AppColors.text;
  Color get textSoft => dark ? const Color(0xFFC4C4CA) : AppColors.textSoft;
  Color get textMute => dark ? const Color(0xFFA7A7AF) : AppColors.textMute;
  Color get border => dark ? const Color(0xFF38383D) : AppColors.border;
  Color get white => dark ? const Color(0xFF17171B) : AppColors.white;
  Color get alertBorder =>
      dark ? const Color(0xFF704047) : const Color(0xFFF3C6C6);
  List<Color> get assistantGradient => const [
    Color(0xFFFFEEF1),
    Color(0xFFF8C9CF),
  ];
}

extension PaletteX on BuildContext {
  AppPalette get palette =>
      AppPalette(Theme.of(this).brightness == Brightness.dark);
}

class AppText {
  static TextStyle heading(
    BuildContext c,
    double size, {
    FontWeight w = FontWeight.w600,
    Color? color,
    double? height,
  }) => TextStyle(
    fontFamily: 'Poppins',
    fontFamilyFallback: const ['sans-serif'],
    fontSize: c.u(size),
    fontWeight: w,
    color: color ?? c.palette.text,
    height: height,
  );

  static TextStyle body(
    BuildContext c,
    double size, {
    FontWeight w = FontWeight.w400,
    Color? color,
    double? height,
  }) => TextStyle(
    fontFamily: 'Inter',
    fontFamilyFallback: const ['sans-serif'],
    fontSize: c.u(size),
    fontWeight: w,
    color: color ?? c.palette.textSoft,
    height: height,
  );
}

class AidWiseFadeTransitions extends PageTransitionsBuilder {
  const AidWiseFadeTransitions();

  @override
  Duration get transitionDuration => const Duration(milliseconds: 180);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return FadeTransition(
      opacity: animation.drive(CurveTween(curve: Curves.easeInOut)),
      child: child,
    );
  }
}

ThemeData buildTheme([Brightness brightness = Brightness.light]) {
  final palette = AppPalette(brightness == Brightness.dark);
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.red,
    brightness: brightness,
    primary: palette.red,
    onPrimary: palette.dark ? const Color(0xFF301012) : Colors.white,
    surface: palette.white,
    onSurface: palette.text,
  );
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: palette.white,
    splashFactory: InkRipple.splashFactory,
    fontFamily: 'Inter',
    pageTransitionsTheme: PageTransitionsTheme(
      builders: {
        for (final platform in TargetPlatform.values)
          platform: const AidWiseFadeTransitions(),
      },
    ),
  );
}
