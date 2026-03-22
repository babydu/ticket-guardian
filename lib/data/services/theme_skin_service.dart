import 'package:flutter/material.dart';

enum AppThemeMode { light, dark, system }

class ThemePreset {
  final String id;
  final String name;
  final Color primaryColor;
  final Color secondaryColor;
  final Color backgroundColor;
  final Color surfaceColor;
  final Brightness brightness;

  const ThemePreset({
    required this.id,
    required this.name,
    required this.primaryColor,
    required this.secondaryColor,
    required this.backgroundColor,
    required this.surfaceColor,
    required this.brightness,
  });
}

class ThemeSkinService {
  static const List<ThemePreset> presetThemes = [
    ThemePreset(
      id: 'default_blue',
      name: '经典蓝',
      primaryColor: Color(0xFF2563EB),
      secondaryColor: Color(0xFF10B981),
      backgroundColor: Color(0xFFFFFFFF),
      surfaceColor: Color(0xFFF9FAFB),
      brightness: Brightness.light,
    ),
    ThemePreset(
      id: 'default_dark',
      name: '暗夜黑',
      primaryColor: Color(0xFF3B82F6),
      secondaryColor: Color(0xFF34D399),
      backgroundColor: Color(0xFF1F2937),
      surfaceColor: Color(0xFF374151),
      brightness: Brightness.dark,
    ),
    ThemePreset(
      id: 'forest_green',
      name: '森林绿',
      primaryColor: Color(0xFF059669),
      secondaryColor: Color(0xFF10B981),
      backgroundColor: Color(0xFFF0FDF4),
      surfaceColor: Color(0xFFDCFCE7),
      brightness: Brightness.light,
    ),
    ThemePreset(
      id: 'sunset_orange',
      name: '落日橙',
      primaryColor: Color(0xFFF97316),
      secondaryColor: Color(0xFFFBBF24),
      backgroundColor: Color(0xFFFFFBEB),
      surfaceColor: Color(0xFFFEF3C7),
      brightness: Brightness.light,
    ),
    ThemePreset(
      id: 'lavender_purple',
      name: '薰衣草紫',
      primaryColor: Color(0xFF8B5CF6),
      secondaryColor: Color(0xFFA78BFA),
      backgroundColor: Color(0xFFFAF5FF),
      surfaceColor: Color(0xFFEDE9FE),
      brightness: Brightness.light,
    ),
    ThemePreset(
      id: 'rose_pink',
      name: '玫瑰粉',
      primaryColor: Color(0xFFEC4899),
      secondaryColor: Color(0xFFF472B6),
      backgroundColor: Color(0xFFFDF2F8),
      surfaceColor: Color(0xFFFCE7F3),
      brightness: Brightness.light,
    ),
  ];

  ThemePreset _currentPreset = presetThemes[0];
  Color? _customPrimaryColor;

  ThemePreset get currentPreset => _currentPreset;
  Color? get customPrimaryColor => _customPrimaryColor;

  Future<void> setPreset(String presetId) async {
    _currentPreset = presetThemes.firstWhere(
      (p) => p.id == presetId,
      orElse: () => presetThemes[0],
    );
    _customPrimaryColor = null;
  }

  Future<void> setCustomColor(Color color) async {
    _customPrimaryColor = color;
  }

  Future<void> resetToDefault() async {
    _currentPreset = presetThemes[0];
    _customPrimaryColor = null;
  }

  List<ThemePreset> get availablePresets => presetThemes;

  ThemeData buildLightTheme() {
    final primary = _customPrimaryColor ?? _currentPreset.primaryColor;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: primary,
      scaffoldBackgroundColor: _currentPreset.backgroundColor,
      colorScheme: ColorScheme.light(
        primary: primary,
        secondary: _currentPreset.secondaryColor,
        surface: _currentPreset.surfaceColor,
      ),
    );
  }

  ThemeData buildDarkTheme() {
    final primary = _customPrimaryColor ?? _currentPreset.primaryColor;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: primary,
      scaffoldBackgroundColor: _currentPreset.backgroundColor,
      colorScheme: ColorScheme.dark(
        primary: primary,
        secondary: _currentPreset.secondaryColor,
        surface: _currentPreset.surfaceColor,
      ),
    );
  }
}
