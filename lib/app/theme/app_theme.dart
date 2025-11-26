// lib/core/theme/app_theme.dart
import 'package:flutter/material.dart';

// Custom theme extension for additional colors
class AppColors extends ThemeExtension<AppColors> {
  final Color? warning;
  final Color? info;
  final Color? error;
  final Color? success;

  const AppColors({
    this.warning,
    this.info,
    this.error,
    this.success,
  });

  @override
  AppColors copyWith({
    Color? warning,
    Color? info,
    Color? error,
    Color? success,
  }) {
    return AppColors(
      warning: warning ?? this.warning,
      info: info ?? this.info,
      error: error ?? this.error,
      success: success ?? this.success,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) {
      return this;
    }
    return AppColors(
      warning: Color.lerp(warning, other.warning, t),
      info: Color.lerp(info, other.info, t),
      error: Color.lerp(error, other.error, t),
      success: Color.lerp(success, other.success, t),
    );
  }
}

class AppTheme {
  // Updated Color Palette based on provided colors
  static const Color primaryColor = Color(0xFF003366); // Dark blue from image
  static const Color primaryVariant = Color(0xFF002244); // Darker variant
  static const Color secondaryColor = Color(0xFFFFA500); // Orange from image
  static const Color accentColor = Color(0xFFFFA500); // Orange accent
  static const Color errorColor = Color(0xFFD32F2F);
  static const Color warningColor = Color(0xFFFFA500); // Using the orange for warnings
  static const Color successColor = Color(0xFF388E3C);
  static const Color infoColor = Color(0xFF1976D2);
  static const Color textPrimaryColor = Color(0xFF212121);
  static const Color textSecondaryColor = Color(0xFF757575);
  static const Color textHintColor = Color(0xFF9E9E9E);
  // Background colors using the gray from image
  static const Color backgroundColor = Color(0xFFF5F5F5);
  static const Color surfaceColor = Colors.white;
  static const Color cardColor = Color(0xFFFEFEFE);
  static const Color neutralGray = Color(0xFFDDDDDD); // Light gray from image

  // Light Theme
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    primarySwatch: _createMaterialColor(primaryColor),
    primaryColor: primaryColor,
    scaffoldBackgroundColor: backgroundColor,

    extensions: const <ThemeExtension<dynamic>>[
      AppColors(
        warning: warningColor,
        info: infoColor,
        error: errorColor,
        success: successColor,
      ),
    ],

    colorScheme: const ColorScheme.light(
      primary: primaryColor,
      primaryContainer: Color(0xFFE3F2FD), // Light blue container
      secondary: secondaryColor,
      secondaryContainer: Color(0xFFFFF3E0), // Light orange container
      tertiary: accentColor,
      tertiaryContainer: Color(0xFFFFF8E1),
      error: errorColor,
      errorContainer: Color(0xFFFFEBEE),
      background: backgroundColor,
      surface: surfaceColor,
      surfaceVariant: neutralGray,
      onPrimary: Colors.white,
      onPrimaryContainer: primaryColor,
      onSecondary: Colors.white,
      onSecondaryContainer: Color(0xFFB71C1C),
      onTertiary: Colors.white,
      onTertiaryContainer: Color(0xFFB71C1C),
      onBackground: primaryColor,
      onSurface: primaryColor,
      onSurfaceVariant: Color(0xFF424242),
      outline: Color(0xFFBDBDBD),
      outlineVariant: neutralGray,
    ),

    // Enhanced AppBar Theme with new colors
    appBarTheme: const AppBarTheme(
      backgroundColor: primaryColor,
      foregroundColor: Colors.white,
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
      iconTheme: IconThemeData(
        color: Colors.white,
        size: 24,
      ),
    ),

    // Enhanced Button Themes
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 2,
        shadowColor: primaryColor.withOpacity(0.3),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: primaryColor,
        side: const BorderSide(color: primaryColor, width: 2),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    ),

    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: secondaryColor,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    ),

    // Enhanced Input Theme
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFFFAFAFA),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: neutralGray),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: neutralGray, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: primaryColor, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: errorColor, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: errorColor, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      hintStyle: const TextStyle(
        color: Color(0xFF9E9E9E),
        fontSize: 16,
      ),
      labelStyle: const TextStyle(
        color: Color(0xFF424242),
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
    ),

    // Enhanced Card Theme
    cardTheme: CardThemeData(
      color: cardColor,
      elevation: 4,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      margin: const EdgeInsets.all(8),
    ),

    // FAB Theme
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: secondaryColor,
      foregroundColor: Colors.white,
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
    ),

    // Bottom Navigation Theme
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: surfaceColor,
      selectedItemColor: primaryColor,
      unselectedItemColor: const Color(0xFF9E9E9E),
      type: BottomNavigationBarType.fixed,
      elevation: 8,
      selectedLabelStyle: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
      unselectedLabelStyle: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
      ),
    ),
  );

  // Dark Theme
  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    primarySwatch: _createMaterialColor(primaryColor),
    primaryColor: primaryColor,
    scaffoldBackgroundColor: const Color(0xFF121212),

    extensions: const <ThemeExtension<dynamic>>[
      AppColors(
        warning: warningColor,
        info: infoColor,
        error: errorColor,
        success: successColor,
      ),
    ],

    colorScheme: const ColorScheme.dark(
      primary: Color(0xFF4A90E2), // Lighter blue for dark theme
      primaryContainer: primaryColor,
      secondary: secondaryColor,
      secondaryContainer: Color(0xFFE65100),
      tertiary: accentColor,
      tertiaryContainer: Color(0xFFE65100),
      error: Color(0xFFB71C1C),
      errorContainer: Color(0xFFB71C1C),
      background: Color(0xFF121212),
      surface: Color(0xFF1E1E1E),
      surfaceVariant: Color(0xFF424242),
      onPrimary: Colors.white,
      onPrimaryContainer: Colors.white,
      onSecondary: Colors.white,
      onSecondaryContainer: Colors.white,
      onTertiary: Colors.white,
      onTertiaryContainer: Colors.white,
      onBackground: Colors.white,
      onSurface: Colors.white,
      onSurfaceVariant: Color(0xFFE0E0E0),
      outline: Color(0xFF757575),
      outlineVariant: Color(0xFF424242),
    ),

    // Dark theme AppBar
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF1E1E1E),
      foregroundColor: Colors.white,
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
      iconTheme: IconThemeData(
        color: Colors.white,
        size: 24,
      ),
    ),
  );

  // Helper method to create MaterialColor
  static MaterialColor _createMaterialColor(Color color) {
    List strengths = <double>[.05];
    Map<int, Color> swatch = {};
    final int r = color.red, g = color.green, b = color.blue;

    for (int i = 1; i < 10; i++) {
      strengths.add(0.1 * i);
    }
    for (var strength in strengths) {
      final double ds = 0.5 - strength;
      swatch[(strength * 1000).round()] = Color.fromRGBO(
        r + ((ds < 0 ? r : (255 - r)) * ds).round(),
        g + ((ds < 0 ? g : (255 - g)) * ds).round(),
        b + ((ds < 0 ? b : (255 - b)) * ds).round(),
        1,
      );
    }
    return MaterialColor(color.value, swatch);
  }

  // Helper method to get theme extension colors
  static AppColors of(BuildContext context) {
    return Theme.of(context).extension<AppColors>() ?? const AppColors();
  }
}