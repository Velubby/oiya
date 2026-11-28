import 'package:flutter/material.dart';

/// Every color, spacing step, and type style in the app lives here.
class OiyaColors {
  const OiyaColors({
    required this.canvas,
    required this.ink,
    required this.inkSoft,
    required this.muted,
    required this.rule,
    required this.ruleSoft,
  });

  final Color canvas, ink, inkSoft, muted, rule, ruleSoft;

  static const light = OiyaColors(
    canvas: Color(0xFFFAFAFA),
    ink: Color(0xFF111111),
    inkSoft: Color(0xFF333333),
    muted: Color(0xFF666666),
    rule: Color(0xFFD4D4D4),
    ruleSoft: Color(0xFFE6E6E6),
  );

  static const dark = OiyaColors(
    canvas: Color(0xFF111111),
    ink: Color(0xFFFAFAFA),
    inkSoft: Color(0xFFDDDDDD),
    muted: Color(0xFF999999),
    rule: Color(0xFF333333),
    ruleSoft: Color(0xFF222222),
  );

  static OiyaColors of(BuildContext context) => Theme.of(context).brightness == Brightness.dark ? dark : light;
}

class OiyaSpace {
  static const double xxs = 4, xs = 8, sm = 12, md = 16, lg = 24, xl = 32;
  static const double xxl = 48, section = 56;
}

class OiyaType {
  static TextStyle _t(
    OiyaColors c,
    double size,
    double height,
    FontWeight weight,
    double spacing, {
    Color? color,
    String? family,
  }) => TextStyle(
    color: color ?? c.ink,
    fontFamily: family,
    fontSize: size,
    height: height,
    fontWeight: weight,
    letterSpacing: spacing,
  );

  static TextStyle hero(OiyaColors c) => _t(c, 42, .98, FontWeight.w700, -2);
  static TextStyle display(OiyaColors c) => _t(c, 32, 1.05, FontWeight.w600, -.8);
  static TextStyle rowTitle(OiyaColors c) => _t(c, 18, 1.25, FontWeight.w500, -.2);
  static TextStyle note(OiyaColors c) => _t(c, 20, 1.35, FontWeight.w400, -.3);
  static TextStyle body(OiyaColors c) => _t(c, 16, 1.5, FontWeight.w400, -.1, color: c.inkSoft);
  static TextStyle meta(OiyaColors c) => _t(c, 13, 1.4, FontWeight.w400, 0, color: c.muted);
  static TextStyle label(OiyaColors c) => _t(c, 11, 1.4, FontWeight.w500, .8, color: c.muted, family: 'monospace');
  static TextStyle mono(OiyaColors c, {double size = 11, Color? color}) =>
      _t(c, size, 1.4, FontWeight.w500, .5, color: color, family: 'monospace');
  static TextStyle wordmark(OiyaColors c) => _t(c, 17, 1, FontWeight.w700, -.5);

  static const button = TextStyle(fontSize: 15, height: 1, fontWeight: FontWeight.w600, letterSpacing: .2);
}

class OiyaTheme {
  static ThemeData light() => _build(Brightness.light, OiyaColors.light);

  static ThemeData dark() => _build(Brightness.dark, OiyaColors.dark);

  static ThemeData _build(Brightness brightness, OiyaColors c) {
    final base = ThemeData(brightness: brightness, useMaterial3: true);
    final shape = const RoundedRectangleBorder();
    final scheme = ColorScheme.fromSeed(seedColor: c.ink, brightness: brightness).copyWith(
      primary: c.ink,
      onPrimary: c.canvas,
      secondary: c.ink,
      onSecondary: c.canvas,
      surface: c.canvas,
      onSurface: c.ink,
      outline: c.rule,
      outlineVariant: c.ruleSoft,
      surfaceContainerHighest: c.ruleSoft,
      error: c.ink,
      onError: c.canvas,
    );
    final text = base.textTheme
        .apply(bodyColor: c.ink, displayColor: c.ink)
        .copyWith(
          displayLarge: OiyaType.hero(c),
          headlineMedium: OiyaType.display(c),
          titleLarge: OiyaType.rowTitle(c),
          titleMedium: OiyaType.note(c),
          bodyLarge: OiyaType.body(c),
          bodyMedium: OiyaType.body(c),
          bodySmall: OiyaType.meta(c),
          labelSmall: OiyaType.label(c),
        );

    return base.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: c.canvas,
      canvasColor: c.canvas,
      textTheme: text,
      inputDecorationTheme: InputDecorationTheme(
        border: InputBorder.none,
        hintStyle: OiyaType.note(c).copyWith(color: c.muted),
        contentPadding: EdgeInsets.zero,
        isDense: true,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: c.ink,
        contentTextStyle: OiyaType.body(c).copyWith(color: c.canvas),
        actionTextColor: c.canvas,
        behavior: SnackBarBehavior.fixed,
        shape: shape,
        elevation: 0,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.canvas,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: c.canvas,
        modalBarrierColor: c.ink.withValues(alpha: .4),
        shape: shape,
        showDragHandle: false,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.canvas,
        surfaceTintColor: Colors.transparent,
        shape: shape,
        titleTextStyle: OiyaType.display(c),
        contentTextStyle: OiyaType.body(c),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.ink,
          foregroundColor: c.canvas,
          disabledBackgroundColor: c.ruleSoft,
          disabledForegroundColor: c.muted,
          minimumSize: const Size.fromHeight(56),
          shape: shape,
          textStyle: OiyaType.button,
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.ink,
          side: BorderSide(color: c.rule),
          minimumSize: const Size.fromHeight(52),
          shape: shape,
          textStyle: OiyaType.button,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.ink,
          padding: EdgeInsets.zero,
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: shape,
          textStyle: OiyaType.mono(c),
        ),
      ),
      iconTheme: IconThemeData(color: c.ink, size: 20),
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
    );
  }
}
