import 'package:flutter/material.dart';
import 'package:headway/core/theme/app_colors.dart';
import 'package:headway/core/theme/app_spacing.dart';

abstract final class AppTheme {
  static const String fontFamily = 'SFProDisplay';

  static ThemeData get dark => _build(brightness: Brightness.dark, canvas: AppColors.canvasDark, field: AppColors.fieldDark, ink: AppColors.inkDark, line: AppColors.lineDark, muted: AppColors.mutedDark, surface: AppColors.surfaceDark);
  static ThemeData get light => _build(brightness: Brightness.light, canvas: AppColors.canvas, field: AppColors.field, ink: AppColors.ink, line: AppColors.line, muted: AppColors.muted, surface: AppColors.surface);

  static ThemeData _build({required Brightness brightness, required Color canvas, required Color field, required Color ink, required Color line, required Color muted, required Color surface}) => ThemeData(
    appBarTheme: AppBarTheme(backgroundColor: canvas, elevation: 0, foregroundColor: ink, scrolledUnderElevation: 0, surfaceTintColor: AppColors.transparent),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: surface,
      dragHandleColor: line,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.card))),
      showDragHandle: true,
      surfaceTintColor: AppColors.transparent,
    ),
    brightness: brightness,
    chipTheme: ChipThemeData(
      backgroundColor: field,
      deleteIconColor: muted,
      labelStyle: TextStyle(color: ink, fontFamily: fontFamily, fontSize: 14),
      secondaryLabelStyle: TextStyle(color: canvas, fontFamily: fontFamily, fontSize: 14),
      selectedColor: ink,
      shape: const StadiumBorder(),
      showCheckmark: false,
      side: const BorderSide(color: AppColors.transparent),
    ),
    colorScheme: ColorScheme(
      brightness: brightness,
      error: AppColors.accent,
      onError: AppColors.onAccent,
      onPrimary: AppColors.onAccent,
      onSecondary: canvas,
      onSurface: ink,
      onSurfaceVariant: muted,
      outline: muted,
      outlineVariant: line,
      primary: AppColors.accent,
      secondary: ink,
      surface: canvas,
      surfaceContainer: surface,
      surfaceContainerHighest: field,
    ),
    dividerTheme: DividerThemeData(color: line, space: AppSpacing.hairline, thickness: AppSpacing.hairline),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: ink,
        elevation: 0,
        foregroundColor: canvas,
        minimumSize: const Size.fromHeight(AppSpacing.controlHeight),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
        shadowColor: AppColors.transparent,
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontFamily: fontFamily, fontSize: 16, fontWeight: FontWeight.w500),
      ),
    ),
    fontFamily: fontFamily,
    inputDecorationTheme: InputDecorationTheme(
      border: _outline(AppColors.transparent),
      contentPadding: const EdgeInsets.all(AppSpacing.lg),
      enabledBorder: _outline(AppColors.transparent),
      fillColor: field,
      filled: true,
      focusedBorder: _outline(AppColors.transparent),
      hintStyle: TextStyle(color: muted, fontFamily: fontFamily, fontSize: 15),
    ),
    scaffoldBackgroundColor: canvas,
    snackBarTheme: SnackBarThemeData(
      backgroundColor: ink,
      behavior: SnackBarBehavior.floating,
      contentTextStyle: TextStyle(color: canvas, fontFamily: fontFamily, fontSize: 15),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: const WidgetStatePropertyAll(AppColors.onAccent),
      trackColor: WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.selected) ? AppColors.accent : line),
      trackOutlineColor: const WidgetStatePropertyAll(AppColors.transparent),
    ),
    textSelectionTheme: const TextSelectionThemeData(cursorColor: AppColors.accent, selectionHandleColor: AppColors.accent),
    textTheme: TextTheme(
      bodyLarge: TextStyle(color: ink, fontSize: 17, height: 1.55),
      bodyMedium: TextStyle(color: ink, fontSize: 14),
      bodySmall: TextStyle(color: muted, fontSize: 13),
      headlineMedium: TextStyle(color: ink, fontSize: 28, fontWeight: FontWeight.w700, height: 1.15),
      labelSmall: TextStyle(color: muted, fontSize: 11, fontWeight: FontWeight.w500, letterSpacing: 1.2),
      titleLarge: TextStyle(color: ink, fontSize: 22, fontWeight: FontWeight.w700, height: 1.2),
      titleMedium: TextStyle(color: ink, fontSize: 16, fontWeight: FontWeight.w700, height: 1.3),
    ),
    useMaterial3: true,
  );

  static OutlineInputBorder _outline(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppRadius.lg),
    borderSide: BorderSide(color: color, width: AppSpacing.hairline),
  );
}
