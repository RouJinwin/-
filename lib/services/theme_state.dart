import 'package:flutter/material.dart';

class ThemeState extends InheritedWidget {
  final ThemeMode themeMode;
  final VoidCallback toggleTheme;
  final Color? seedColor;
  final ValueChanged<Color?> onColorChanged;

  const ThemeState({
    super.key,
    required this.themeMode,
    required this.toggleTheme,
    required this.seedColor,
    required this.onColorChanged,
    required super.child,
  });

  static ThemeState? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ThemeState>();
  }

  /// 不注册依赖，避免跨路由问题
  static ThemeState? read(BuildContext context) {
    return context
        .getElementForInheritedWidgetOfExactType<ThemeState>()
        ?.widget as ThemeState?;
  }

  @override
  bool updateShouldNotify(ThemeState old) =>
      themeMode != old.themeMode || seedColor != old.seedColor;
}
