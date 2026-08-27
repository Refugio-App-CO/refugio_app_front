import 'package:flutter/material.dart';

import 'app_dimens.dart';

/// Refugio — Material 3 theme.
/// Marca = petróleo (#14606E). El acento de alta visibilidad (#FFD400) NO vive
/// en el ColorScheme a propósito: se expone en [RefugioSafety] para que nadie
/// lo use como color de marca.
class AppTheme {
  static const _fontFamily = 'SourceSans3';
  static const _emergencyFamily = 'Archivo';

  static const ColorScheme lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF14606E),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFB4E9F3),
    onPrimaryContainer: Color(0xFF002B33),
    secondary: Color(0xFF4C6358),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFCEE9DA),
    onSecondaryContainer: Color(0xFF17311F),
    tertiary: Color(0xFF6B5B3E),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFFBEFB8),
    onTertiaryContainer: Color(0xFF5A4800),
    error: Color(0xFFB3261E),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFCE9E7),
    onErrorContainer: Color(0xFF5F1410),
    surface: Color(0xFFFFFFFF),
    onSurface: Color(0xFF101A1C),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF6F9F9),
    surfaceContainer: Color(0xFFEDF2F3),
    surfaceContainerHigh: Color(0xFFE4EDEE),
    surfaceContainerHighest: Color(0xFFDCE4E5),
    onSurfaceVariant: Color(0xFF404C4E),
    outline: Color(0xFF6D7A7C),
    outlineVariant: Color(0xFFDCE4E5),
    inverseSurface: Color(0xFF1D2729),
    onInverseSurface: Color(0xFFE3E9EA),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
  );

  static const ColorScheme darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF7ED6E6),
    onPrimary: Color(0xFF00363F),
    primaryContainer: Color(0xFF004956),
    onPrimaryContainer: Color(0xFFB4E9F3),
    secondary: Color(0xFFB2CCBE),
    onSecondary: Color(0xFF1E3529),
    secondaryContainer: Color(0xFF344B3E),
    onSecondaryContainer: Color(0xFFCEE9DA),
    tertiary: Color(0xFFE3CB92),
    onTertiary: Color(0xFF3D2F00),
    tertiaryContainer: Color(0xFF574400),
    onTertiaryContainer: Color(0xFFFBEFB8),
    error: Color(0xFFFF8A80),
    onError: Color(0xFF5F1410),
    errorContainer: Color(0xFF7A1F18),
    onErrorContainer: Color(0xFFFFDAD5),
    surface: Color(0xFF131C1E),
    onSurface: Color(0xFFE3E9EA),
    surfaceContainerLowest: Color(0xFF0D1416),
    surfaceContainerLow: Color(0xFF131C1E),
    surfaceContainer: Color(0xFF1D2729),
    surfaceContainerHigh: Color(0xFF273133),
    surfaceContainerHighest: Color(0xFF3A4749),
    onSurfaceVariant: Color(0xFFBEC8C9),
    outline: Color(0xFF899799),
    outlineVariant: Color(0xFF3A4749),
    inverseSurface: Color(0xFFE3E9EA),
    onInverseSurface: Color(0xFF131C1E),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
  );

  static const TextTheme textTheme = TextTheme(
    displayLarge: TextStyle(fontFamily: _fontFamily, fontSize: 40, height: 1.1, fontWeight: FontWeight.w700, letterSpacing: -0.4),
    headlineLarge: TextStyle(fontFamily: _fontFamily, fontSize: 32, height: 1.15, fontWeight: FontWeight.w700),
    headlineMedium: TextStyle(fontFamily: _fontFamily, fontSize: 28, height: 1.2, fontWeight: FontWeight.w700),
    headlineSmall: TextStyle(fontFamily: _fontFamily, fontSize: 26, height: 1.2, fontWeight: FontWeight.w700),
    titleLarge: TextStyle(fontFamily: _fontFamily, fontSize: 22, height: 1.2, fontWeight: FontWeight.w600),
    titleMedium: TextStyle(fontFamily: _fontFamily, fontSize: 20, height: 1.25, fontWeight: FontWeight.w600),
    titleSmall: TextStyle(fontFamily: _fontFamily, fontSize: 17, height: 1.3, fontWeight: FontWeight.w600),
    bodyLarge: TextStyle(fontFamily: _fontFamily, fontSize: 16, height: 1.5, fontWeight: FontWeight.w400),
    bodyMedium: TextStyle(fontFamily: _fontFamily, fontSize: 14, height: 1.45, fontWeight: FontWeight.w400),
    bodySmall: TextStyle(fontFamily: _fontFamily, fontSize: 12.5, height: 1.4, fontWeight: FontWeight.w400),
    labelLarge: TextStyle(fontFamily: _fontFamily, fontSize: 16, height: 1.2, fontWeight: FontWeight.w600),
    labelMedium: TextStyle(fontFamily: _fontFamily, fontSize: 13, height: 1.2, fontWeight: FontWeight.w600),
    labelSmall: TextStyle(fontFamily: _fontFamily, fontSize: 11, height: 1.2, fontWeight: FontWeight.w700, letterSpacing: 1.3),
  );

  /// Variante de alta visibilidad — solo modo emergencia.
  static const TextStyle emergencyDisplay =
      TextStyle(fontFamily: _emergencyFamily, fontSize: 46, height: 1.02, fontWeight: FontWeight.w800);
  static const TextStyle emergencyTitle =
      TextStyle(fontFamily: _emergencyFamily, fontSize: 30, height: 1.15, fontWeight: FontWeight.w800);
  static const TextStyle emergencyBody =
      TextStyle(fontFamily: _emergencyFamily, fontSize: 22, height: 1.3, fontWeight: FontWeight.w600);

  static ThemeData light() => _base(lightScheme);
  static ThemeData dark() => _base(darkScheme);

  static ThemeData _base(ColorScheme scheme) {
    final isLight = scheme.brightness == Brightness.light;
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: isLight ? const Color(0xFFF6F9F9) : const Color(0xFF0D1416),
      textTheme: textTheme.apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface),
      extensions: <ThemeExtension<dynamic>>[
        isLight ? RefugioSafety.light : RefugioSafety.dark,
      ],
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleSmall!.copyWith(color: scheme.onSurface),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(AppSize.buttonHeight),
          shape: const StadiumBorder(),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(AppSize.buttonHeight),
          shape: const StadiumBorder(),
          side: BorderSide(color: scheme.primary, width: 1.5),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: const Size(48, 48), textStyle: textTheme.labelLarge),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: false,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpace.md, vertical: AppSpace.md),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: scheme.outline, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: scheme.outline, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: scheme.error, width: 2),
        ),
        labelStyle: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        margin: EdgeInsets.zero,
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide(color: scheme.outlineVariant),
        labelStyle: textTheme.labelMedium,
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm, vertical: AppSpace.sm),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: isLight ? scheme.surface : const Color(0xFF131C1E),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
        ),
        showDragHandle: true,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        height: 76,
        indicatorShape: const StadiumBorder(),
        labelTextStyle: WidgetStatePropertyAll(textTheme.labelMedium),
      ),
      iconTheme: IconThemeData(size: AppSize.icon, color: scheme.onSurface),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, thickness: 1, space: 1),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
      ),
      splashFactory: InkSparkle.splashFactory,
    );
  }
}

/// Escala semántica de seguridad — separada del ColorScheme de marca.
@immutable
class RefugioSafety extends ThemeExtension<RefugioSafety> {
  const RefugioSafety({
    required this.safe,
    required this.onSafe,
    required this.caution,
    required this.onCaution,
    required this.danger,
    required this.onDanger,
    required this.alertHiVis,
    required this.onAlertHiVis,
    required this.pointValidated,
    required this.pointSuggested,
    required this.renderBackground,
  });

  final Color safe, onSafe, caution, onCaution, danger, onDanger;

  /// Acento de altísimo contraste. Uso exclusivo: puntos seguros sobre el
  /// render, alertas y modo emergencia. Nunca como color de marca.
  final Color alertHiVis, onAlertHiVis;
  final Color pointValidated, pointSuggested, renderBackground;

  static const light = RefugioSafety(
    safe: Color(0xFF0F7A3D),
    onSafe: Color(0xFFFFFFFF),
    caution: Color(0xFF9A5B00),
    onCaution: Color(0xFFFFFFFF),
    danger: Color(0xFFB3261E),
    onDanger: Color(0xFFFFFFFF),
    alertHiVis: Color(0xFFFFD400),
    onAlertHiVis: Color(0xFF101A1C),
    pointValidated: Color(0xFFFFD400),
    pointSuggested: Color(0xB3FFD400),
    renderBackground: Color(0xFF101A1C),
  );

  static const dark = RefugioSafety(
    safe: Color(0xFF5FD98B),
    onSafe: Color(0xFF04310F),
    caution: Color(0xFFF2B53C),
    onCaution: Color(0xFF3D2F00),
    danger: Color(0xFFFF8A80),
    onDanger: Color(0xFF5F1410),
    alertHiVis: Color(0xFFFFD400),
    onAlertHiVis: Color(0xFF000000),
    pointValidated: Color(0xFFFFD400),
    pointSuggested: Color(0xB3FFD400),
    renderBackground: Color(0xFF101A1C),
  );

  @override
  RefugioSafety copyWith({
    Color? safe,
    Color? onSafe,
    Color? caution,
    Color? onCaution,
    Color? danger,
    Color? onDanger,
    Color? alertHiVis,
    Color? onAlertHiVis,
    Color? pointValidated,
    Color? pointSuggested,
    Color? renderBackground,
  }) {
    return RefugioSafety(
      safe: safe ?? this.safe,
      onSafe: onSafe ?? this.onSafe,
      caution: caution ?? this.caution,
      onCaution: onCaution ?? this.onCaution,
      danger: danger ?? this.danger,
      onDanger: onDanger ?? this.onDanger,
      alertHiVis: alertHiVis ?? this.alertHiVis,
      onAlertHiVis: onAlertHiVis ?? this.onAlertHiVis,
      pointValidated: pointValidated ?? this.pointValidated,
      pointSuggested: pointSuggested ?? this.pointSuggested,
      renderBackground: renderBackground ?? this.renderBackground,
    );
  }

  @override
  RefugioSafety lerp(ThemeExtension<RefugioSafety>? other, double t) {
    if (other is! RefugioSafety) return this;
    return RefugioSafety(
      safe: Color.lerp(safe, other.safe, t)!,
      onSafe: Color.lerp(onSafe, other.onSafe, t)!,
      caution: Color.lerp(caution, other.caution, t)!,
      onCaution: Color.lerp(onCaution, other.onCaution, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      onDanger: Color.lerp(onDanger, other.onDanger, t)!,
      alertHiVis: Color.lerp(alertHiVis, other.alertHiVis, t)!,
      onAlertHiVis: Color.lerp(onAlertHiVis, other.onAlertHiVis, t)!,
      pointValidated: Color.lerp(pointValidated, other.pointValidated, t)!,
      pointSuggested: Color.lerp(pointSuggested, other.pointSuggested, t)!,
      renderBackground: Color.lerp(renderBackground, other.renderBackground, t)!,
    );
  }
}
