import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

/// Locale initialization helper for the app
class LocaleHelper {
  static bool _isInitialized = false;

  /// Initialize date formatting locales
  static Future<void> initializeLocales() async {
    if (_isInitialized) return;

    try {
      print('🌍 LocaleHelper: Initializing date formatting locales...');

      // Initialize common locales
      await Future.wait([
        initializeDateFormatting('ar', null).catchError((e) {
          print('⚠️ LocaleHelper: Arabic locale initialization failed: $e');
          return null;
        }),
        initializeDateFormatting('en', null).catchError((e) {
          print('⚠️ LocaleHelper: English locale initialization failed: $e');
          return null;
        }),
        initializeDateFormatting('en_US', null).catchError((e) {
          print('⚠️ LocaleHelper: en_US locale initialization failed: $e');
          return null;
        }),
      ]);

      _isInitialized = true;
      print('✅ LocaleHelper: Locale initialization completed');
    } catch (e) {
      print('❌ LocaleHelper: General locale initialization error: $e');
      _isInitialized = false;
    }
  }

  /// Safe date formatting with multiple fallback options
  static String formatDate(DateTime date, {String? locale, String pattern = 'dd/MM/yyyy'}) {
    try {
      // Try with specified locale or Arabic
      final targetLocale = locale ?? 'ar';
      return DateFormat(pattern, targetLocale).format(date);
    } catch (e) {
      try {
        // Fallback to English
        print('⚠️ LocaleHelper: $locale locale failed, trying English: $e');
        return DateFormat(pattern, 'en').format(date);
      } catch (e2) {
        try {
          // Fallback to default locale
          print('⚠️ LocaleHelper: English locale failed, trying default: $e2');
          return DateFormat(pattern).format(date);
        } catch (e3) {
          // Final fallback to manual formatting
          print('⚠️ LocaleHelper: All locales failed, using manual format: $e3');
          return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
        }
      }
    }
  }

  /// Safe time formatting
  static String formatTime(DateTime date, {String? locale}) {
    try {
      final targetLocale = locale ?? 'ar';
      return DateFormat('HH:mm', targetLocale).format(date);
    } catch (e) {
      return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    }
  }

  /// Safe date and time formatting
  static String formatDateTime(DateTime date, {String? locale}) {
    final dateStr = formatDate(date, locale: locale);
    final timeStr = formatTime(date, locale: locale);
    return '$dateStr - $timeStr';
  }

  /// Check if locale is initialized
  static bool get isInitialized => _isInitialized;
}

/// Extension for easier date formatting
extension DateTimeFormatting on DateTime {
  String toFormattedDate({String? locale}) {
    return LocaleHelper.formatDate(this, locale: locale);
  }

  String toFormattedTime({String? locale}) {
    return LocaleHelper.formatTime(this, locale: locale);
  }

  String toFormattedDateTime({String? locale}) {
    return LocaleHelper.formatDateTime(this, locale: locale);
  }
}