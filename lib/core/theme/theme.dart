
library;

import 'package:material_ui/material_ui.dart';

/// Colour tokens.
abstract final class VilioColors {
  static const Color primary = Color(0xFF218653);
  static const Color primaryPressed = Color(0xFF1A6E43);
  static const Color primarySoft = Color(0xFFE5F4EA);
  static const Color onPrimary = Color(0xFFFFFFFF);

  /// The prototype's darker green, also used as text on [primarySoft].
  static const Color secondary = Color(0xFF1A6E43);
  static const Color onSecondary = Color(0xFFFFFFFF);

  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF3F4F4);

  static const Color text = Color(0xFF202824);
  static const Color textMuted = Color(0xFF65716A);
  static const Color border = Color(0xFFD9DEDA);
  static const Color disabled = Color(0xFFD9DEDA);
  static const Color scrim = Color(0x80202824);

  static const Color success = Color(0xFF1A6E43);
  static const Color successSoft = Color(0xFFE5F4EA);
  static const Color error = Color(0xFFBA3333);
  static const Color onError = Color(0xFFFFFFFF);

  /// Not in prototype: pending states there are plain grey.
  static const Color warning = Color(0xFF8A5A00);
  static const Color warningSoft = Color(0xFFFFF3D6);
}

/// Typography tokens.
abstract final class VilioTypography {
  static const String fontFamily = 'Inter';
  static const List<String> fontFallback = <String>['Roboto', 'sans-serif'];

  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semiBold = FontWeight.w600;

  static const double size11 = 11;
  static const double size12 = 12;
  static const double size13 = 13;
  static const double size14 = 14;
  static const double size15 = 15;
  static const double size16 = 16;
  static const double size18 = 18;
  static const double size20 = 20;
  static const double size22 = 22;
  static const double size24 = 24;
  static const double size28 = 28;

  static const double lineTight = 1.2;
  static const double lineSnug = 1.3;
  static const double lineBody = 1.45;
  static const double lineRelaxed = 1.5;

  static TextStyle _style(
    double size,
    FontWeight weight,
    double height, [
    Color color = VilioColors.text,
  ]) {
    return TextStyle(
      fontFamily: fontFamily,
      fontFamilyFallback: fontFallback,
      fontSize: size,
      fontWeight: weight,
      height: height,
      color: color,
    );
  }

  static final TextTheme textTheme = TextTheme(
    displaySmall: _style(size28, semiBold, lineTight),
    headlineLarge: _style(size28, semiBold, lineTight),
    headlineMedium: _style(size24, semiBold, lineSnug),
    headlineSmall: _style(size22, semiBold, lineSnug),
    titleLarge: _style(size20, semiBold, lineSnug),
    titleMedium: _style(size18, semiBold, lineSnug),
    titleSmall: _style(size16, semiBold, lineSnug),
    bodyLarge: _style(size16, regular, lineRelaxed),
    bodyMedium: _style(size14, regular, lineRelaxed),
    bodySmall: _style(size13, regular, lineBody, VilioColors.textMuted),
    labelLarge: _style(size16, medium, lineSnug),
    labelMedium: _style(size14, medium, lineSnug),
    labelSmall: _style(size11, medium, lineSnug),
  );
}

/// Spacing scale in logical pixels.
abstract final class VilioSpacing {
  static const double xxs = 4;
  static const double xs = 6;
  static const double sm = 8;
  static const double md = 10;
  static const double lg = 12;
  static const double xl = 14;
  static const double xxl = 16;
  static const double page = 20;
  static const double section = 24;
  static const double block = 28;
}

/// Corner radii.
abstract final class VilioRadius {
  static const double thumbnail = 8;
  static const double small = 10;
  static const double control = 12;
  static const double field = 14;
  static const double card = 16;
  static const double sheet = 20;
  static const double pill = 999;
}

/// The prototype is flat: borders and a scrim give depth, not shadows.
abstract final class VilioElevation {
  static const double none = 0;
  static const List<BoxShadow> shadowNone = <BoxShadow>[];
  static const double borderWidth = 1;
  static const double focusWidth = 2;
}

/// Icon sizes and control dimensions.
abstract final class VilioIconSize {
  static const double xs = 14;
  static const double sm = 18;
  static const double md = 20;
  static const double lg = 24;
  static const double xl = 28;
  static const double xxl = 32;

  /// Stroke width of the prototype's outline icons on a 24 px grid.
  static const double stroke = 1.8;
}

abstract final class VilioSizes {
  static const double touchTarget = 48;
  static const double controlHeight = 52;
  static const double navigationHeight = 72;
}

/// Theme definitions.
abstract final class VilioTheme {
  static const ColorScheme lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: VilioColors.primary,
    onPrimary: VilioColors.onPrimary,
    primaryContainer: VilioColors.primarySoft,
    onPrimaryContainer: VilioColors.primaryPressed,
    secondary: VilioColors.secondary,
    onSecondary: VilioColors.onSecondary,
    secondaryContainer: VilioColors.primarySoft,
    onSecondaryContainer: VilioColors.primaryPressed,
    error: VilioColors.error,
    onError: VilioColors.onError,
    surface: VilioColors.surface,
    onSurface: VilioColors.text,
    onSurfaceVariant: VilioColors.textMuted,
    surfaceContainerHighest: VilioColors.surfaceMuted,
    outline: VilioColors.border,
    outlineVariant: VilioColors.border,
    scrim: VilioColors.scrim,
  );

  static OutlineInputBorder _inputBorder(
    Color color, [
    double width = VilioElevation.borderWidth,
  ]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(VilioRadius.control),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  static RoundedRectangleBorder _shape(double radius) {
    return RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius));
  }

  static ThemeData get light {
    final TextTheme text = VilioTypography.textTheme;
    const Size buttonSize = Size(64, VilioSizes.controlHeight);

    return ThemeData(
      useMaterial3: true,
      colorScheme: lightColorScheme,
      textTheme: text,
      fontFamily: VilioTypography.fontFamily,
      fontFamilyFallback: VilioTypography.fontFallback,
      scaffoldBackgroundColor: VilioColors.background,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      iconTheme: const IconThemeData(
        size: VilioIconSize.lg,
        color: VilioColors.text,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: VilioColors.background,
        foregroundColor: VilioColors.text,
        elevation: VilioElevation.none,
        scrolledUnderElevation: VilioElevation.none,
        titleTextStyle: text.titleMedium,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          disabledBackgroundColor: VilioColors.disabled,
          disabledForegroundColor: VilioColors.textMuted,
          minimumSize: buttonSize,
          textStyle: text.labelLarge,
          shape: _shape(VilioRadius.control),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: VilioColors.text,
          minimumSize: buttonSize,
          textStyle: text.labelLarge,
          side: const BorderSide(color: VilioColors.border),
          shape: _shape(VilioRadius.control),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        contentPadding: const EdgeInsets.all(VilioSpacing.xl),
        hintStyle: text.bodyLarge?.copyWith(color: VilioColors.textMuted),
        enabledBorder: _inputBorder(VilioColors.border),
        disabledBorder: _inputBorder(VilioColors.border),
        focusedBorder: _inputBorder(
          VilioColors.primary,
          VilioElevation.focusWidth,
        ),
        errorBorder: _inputBorder(VilioColors.error),
        focusedErrorBorder: _inputBorder(
          VilioColors.error,
          VilioElevation.focusWidth,
        ),
      ),
      cardTheme: CardThemeData(
        color: VilioColors.surface,
        elevation: VilioElevation.none,
        margin: EdgeInsets.zero,
        shape: _shape(VilioRadius.card)
            .copyWith(side: const BorderSide(color: VilioColors.border)),
      ),
      dividerTheme: const DividerThemeData(
        color: VilioColors.border,
        thickness: VilioElevation.borderWidth,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: VilioColors.surface,
        modalBarrierColor: VilioColors.scrim,
        elevation: VilioElevation.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(VilioRadius.sheet),
          ),
        ),
      ),
    );
  }
}