import 'package:flutter/material.dart';
import 'colors.dart';
import 'text_styles.dart';

/// 应用主题配置
class AppTheme {
  /// 浅色主题
  static final ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    primaryColor: AppColors.primaryColor,
    primaryColorDark: AppColors.primaryDarkColor,
    secondaryHeaderColor: AppColors.secondaryColor,
    scaffoldBackgroundColor: AppColors.backgroundColorLight,
    cardColor: AppColors.cardColorLight,
    textTheme: _buildTextTheme(Brightness.light),
    elevatedButtonTheme: _buildElevatedButtonThemeData(Brightness.light),
    inputDecorationTheme: _buildInputDecorationTheme(Brightness.light),
    snackBarTheme: _buildSnackBarTheme(Brightness.light),
    colorScheme: ColorScheme.fromSwatch(
      brightness: Brightness.light,
      primarySwatch: Colors.green,
    ).copyWith(
      surface: AppColors.backgroundColorLight,
      secondary: AppColors.secondaryColor,
    ),
  );

  /// 深色主题
  static final ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    primaryColor: AppColors.primaryColor,
    primaryColorDark: AppColors.primaryDarkColor,
    secondaryHeaderColor: AppColors.secondaryColor,
    scaffoldBackgroundColor: AppColors.backgroundColorDark,
    cardColor: AppColors.cardColorDark,
    textTheme: _buildTextTheme(Brightness.dark),
    elevatedButtonTheme: _buildElevatedButtonThemeData(Brightness.dark),
    inputDecorationTheme: _buildInputDecorationTheme(Brightness.dark),
    snackBarTheme: _buildSnackBarTheme(Brightness.dark),
    colorScheme: ColorScheme.fromSwatch(
      brightness: Brightness.dark,
      primarySwatch: Colors.green,
    ).copyWith(
      surface: AppColors.backgroundColorDark,
      secondary: AppColors.secondaryColor,
    ),
  );

  /// 构建文本主题
  static TextTheme _buildTextTheme(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;
    return TextTheme(
      headlineLarge: AppTextStyles.headlineLarge.copyWith(
        color: isDark ? AppColors.textPrimaryColorDark : AppColors.textPrimaryColorLight,
      ),
      headlineMedium: AppTextStyles.headlineMedium.copyWith(
        color: isDark ? AppColors.textPrimaryColorDark : AppColors.textPrimaryColorLight,
      ),
      headlineSmall: AppTextStyles.headlineSmall.copyWith(
        color: isDark ? AppColors.textPrimaryColorDark : AppColors.textPrimaryColorLight,
      ),
      titleLarge: AppTextStyles.titleLarge.copyWith(
        color: isDark ? AppColors.textPrimaryColorDark : AppColors.textPrimaryColorLight,
      ),
      titleMedium: AppTextStyles.titleMedium.copyWith(
        color: isDark ? AppColors.textPrimaryColorDark : AppColors.textPrimaryColorLight,
      ),
      titleSmall: AppTextStyles.titleSmall.copyWith(
        color: isDark ? AppColors.textPrimaryColorDark : AppColors.textPrimaryColorLight,
      ),
      bodyLarge: AppTextStyles.bodyLarge.copyWith(
        color: isDark ? AppColors.textPrimaryColorDark : AppColors.textPrimaryColorLight,
      ),
      bodyMedium: AppTextStyles.bodyMedium.copyWith(
        color: isDark ? AppColors.textSecondaryColorDark : AppColors.textSecondaryColorLight,
      ),
      bodySmall: AppTextStyles.bodySmall.copyWith(
        color: isDark ? AppColors.textSecondaryColorDark : AppColors.textSecondaryColorLight,
      ),
      labelLarge: AppTextStyles.labelLarge.copyWith(
        color: isDark ? AppColors.textPrimaryColorDark : AppColors.textPrimaryColorLight,
      ),
      labelMedium: AppTextStyles.labelMedium.copyWith(
        color: isDark ? AppColors.textSecondaryColorDark : AppColors.textSecondaryColorLight,
      ),
      labelSmall: AppTextStyles.labelSmall.copyWith(
        color: isDark ? AppColors.textSecondaryColorDark : AppColors.textSecondaryColorLight,
      ),
    );
  }

  /// 构建悬浮按钮主题
  static ElevatedButtonThemeData _buildElevatedButtonThemeData(Brightness brightness) {
    return ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8.0),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        textStyle: AppTextStyles.labelLarge,
      ),
    );
  }

  /// 构建输入框主题
  static InputDecorationTheme _buildInputDecorationTheme(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;
    return InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.0),
        borderSide: BorderSide(
          color: isDark ? AppColors.borderColorDark : AppColors.borderColorLight,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.0),
        borderSide: BorderSide(
          color: isDark ? AppColors.borderColorDark : AppColors.borderColorLight,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.0),
        borderSide: BorderSide(
          color: AppColors.primaryColor,
          width: 2.0,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.0),
        borderSide: BorderSide(
          color: AppColors.errorColor,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.0),
        borderSide: BorderSide(
          color: AppColors.errorColor,
          width: 2.0,
        ),
      ),
      hintStyle: AppTextStyles.bodyMedium.copyWith(
        color: isDark ? AppColors.textSecondaryColorDark : AppColors.textSecondaryColorLight,
      ),
      labelStyle: AppTextStyles.bodyMedium.copyWith(
        color: isDark ? AppColors.textSecondaryColorDark : AppColors.textSecondaryColorLight,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
    );
  }

  /// 构建SnackBar主题
  static SnackBarThemeData _buildSnackBarTheme(Brightness brightness) {
    return SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8.0),
      ),
      contentTextStyle: AppTextStyles.bodyMedium.copyWith(
        color: Colors.white,
      ),
    );
  }
}
