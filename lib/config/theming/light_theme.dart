import 'package:flutter/material.dart';

import '../../core/utils/text_styles.dart';
import '../brand/app_brand.dart';
import 'app_colors.dart';

const Color _onSurface = Color(0xFF1B1B1F),
  _outline = Color(0xFFE6E6EA),
  _error = Color(0xFFE53935);

const RoundedRectangleBorder _buttonShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(14.0))
);

OutlineInputBorder _inputBorder(Color color)
=> OutlineInputBorder(
  borderRadius: const BorderRadius.all(Radius.circular(14.0)),
  borderSide: BorderSide(color: color)
);

final ThemeData lightTheme = ThemeData(
  fontFamily: AppBrand.fontFamily,
  extensions: const <ThemeExtension<dynamic>>[
    AppColors(
      success: Color(0xFF2E9E4F),
      highlightContainer: Color(0xFFFFF1C7),
      onHighlightContainer: Color(0xFF8A5A00),
      mutedContainer: Color(0xFFF1F1F4),
      subtitle: Color(0xFF7A7A85)
    )
  ],
  scaffoldBackgroundColor: const Color(0xFFF7F7F9),
  colorScheme: const ColorScheme(
    brightness: .light,
    primary: AppBrand.primary,
    onPrimary: AppBrand.onPrimary,
    secondary: AppBrand.primary,
    onSecondary: AppBrand.onPrimary,
    surface: Colors.white,
    onSurface: _onSurface,
    error: _error,
    onError: Colors.white,
    errorContainer: Color(0xFFFDECEC),
    outline: _outline,
    outlineVariant: _outline
  ),

  appBarTheme: const AppBarTheme(
    centerTitle: true,
    backgroundColor: Colors.white,
    surfaceTintColor: Colors.transparent,
    scrolledUnderElevation: 0.0,
    foregroundColor: _onSurface,
    titleTextStyle: TextStyle(
      fontFamily: AppBrand.fontFamily,
      color: _onSurface,
      fontSize: 18.0,
      fontWeight: .w700
    )
  ),

  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      elevation: 0.0,
      backgroundColor: AppBrand.primary,
      foregroundColor: AppBrand.onPrimary,
      disabledBackgroundColor: AppBrand.primary.withValues(alpha: 0.5),
      disabledForegroundColor: AppBrand.onPrimary.withValues(alpha: 0.6),
      textStyle: TextStyles.font18Weight700,
      minimumSize: const Size.fromHeight(56.0),
      shape: _buttonShape
    )
  ),

  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: _onSurface,
      textStyle: TextStyles.font18Weight700,
      minimumSize: const Size.fromHeight(56.0),
      side: const BorderSide(color: _outline),
      shape: _buttonShape
    )
  ),

  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: _onSurface,
      textStyle: TextStyles.font14Weight700
    )
  ),

  inputDecorationTheme: InputDecorationThemeData(
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 18.0),
    prefixIconColor: const Color(0xFF7A7A85),
    suffixIconColor: const Color(0xFF7A7A85),
    hintStyle: TextStyles.font14Weight400.copyWith(color: const Color(0xFF9A9AA5)),
    border: _inputBorder(_outline),
    enabledBorder: _inputBorder(_outline),
    focusedBorder: _inputBorder(AppBrand.primary),
    errorBorder: _inputBorder(_error),
    focusedErrorBorder: _inputBorder(_error)
  ),

  checkboxTheme: CheckboxThemeData(
    side: const BorderSide(color: Color(0xFF9A9AA5), width: 1.5),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(6.0))
    ),
    checkColor: const WidgetStatePropertyAll<Color>(AppBrand.onPrimary),
    fillColor: WidgetStateProperty.resolveWith<Color?>(
      (Set<WidgetState> states) => states.contains(WidgetState.selected) ? AppBrand.primary : null
    )
  ),

  dialogTheme: const DialogThemeData(
    backgroundColor: Colors.white,
    surfaceTintColor: Colors.transparent,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(24.0))
    )
  ),

  progressIndicatorTheme: const ProgressIndicatorThemeData(
    color: AppBrand.primary
  ),

  dividerTheme: const DividerThemeData(
    color: _outline,
    thickness: 1.0,
    space: 1.0
  )
);
