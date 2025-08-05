import 'package:flutter/material.dart';
import 'color_scheme.dart';
import 'widget_themes/app_bar_theme.dart';
import 'widget_themes/app_text_theme.dart';
 

class AppTheme {
  AppTheme._();

  factory AppTheme() {
    return instance;
  }

  static final AppTheme instance = AppTheme._();

  ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      appBarTheme: appBarTheme,
      colorScheme: colorSchemeLight,
     
      textTheme: appTextTheme,
      scaffoldBackgroundColor: colorSchemeLight.onSurface
    );
  }
}
