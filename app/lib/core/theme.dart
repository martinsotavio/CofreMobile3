import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static const _semente = Color(0xFF1E6B52); // verde-cofre

  static ThemeData claro() => _base(Brightness.light);
  static ThemeData escuro() => _base(Brightness.dark);

  static ThemeData _base(Brightness brilho) {
    final cores = ColorScheme.fromSeed(seedColor: _semente, brightness: brilho);
    return ThemeData(
      colorScheme: cores,
      useMaterial3: true,
      inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
      cardTheme: const CardThemeData(margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6)),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    );
  }
}
