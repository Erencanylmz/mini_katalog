import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

/// Uygulamanın koyu teması, renk paleti ve ortak gradyanı.
class AppTheme {
  AppTheme._();

  // Renk paleti
  static const Color background = Color(0xFF0E0F1A);
  static const Color surface = Color(0xFF181A2B);
  static const Color surfaceHigh = Color(0xFF23263D);
  static const Color primary = Color(0xFF7C5CFF); // mor
  static const Color secondary = Color(0xFF22D3EE); // turkuaz
  static const Color pink = Color(0xFFFF5C8A);
  static const Color star = Color(0xFFFFC857);
  static const Color textGrey = Color(0xFF9A9CB8);

  /// Butonlarda, seçili çiplerde ve fiyatlarda kullanılan ana gradyan.
  static const LinearGradient mainGradient = LinearGradient(
    colors: [primary, secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static ThemeData get dark {
    final scheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.dark,
    ).copyWith(
      primary: primary,
      secondary: secondary,
      surface: surface,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      // Sayfa geçiş efekti
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: surfaceHigh,
        contentTextStyle: const TextStyle(color: Colors.white),
        actionTextColor: secondary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
