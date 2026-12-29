import 'package:material_ui/material_ui.dart';

/// Couleurs de Fanoosi : sarcelle (lanterne la nuit), safran (lumière), crème.
class AppColors {
  static const primary = Color(0xFF0F6E74);
  static const primaryDark = Color(0xFF0B5357);
  static const primaryLight = Color(0xFFE2F2F1);
  static const saffron = Color(0xFFF2A93B);
  static const saffronDark = Color(0xFFC98316);
  static const saffronLight = Color(0xFFFFF0D6);
  static const cream = Color(0xFFFFF8EE);
  static const card = Colors.white;
  static const ink = Color(0xFF1F2A37);
  static const muted = Color(0xFF5B6472);
  static const line = Color(0xFFE8E1D5);
  static const good = Color(0xFF1E8E5A);
  static const goodLight = Color(0xFFE3F5EB);
  static const bad = Color(0xFFD9572B);
  static const badLight = Color(0xFFFDEBE3);

  static Color fromHex(String hex) {
    final h = hex.replaceAll('#', '');
    return Color(int.parse('FF$h', radix: 16));
  }
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: 'Baloo',
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      secondary: AppColors.saffron,
      surface: AppColors.cream,
    ),
    scaffoldBackgroundColor: AppColors.cream,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: AppColors.ink,
      displayColor: AppColors.ink,
      fontFamily: 'Baloo',
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.cream,
      foregroundColor: AppColors.ink,
      elevation: 0,
      centerTitle: true,
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}

const kRadius = 20.0;

/// Police des chiffres (points, notes, séries).
const kNumberFont = 'Fredoka';

BoxDecoration cardDecoration({Color color = Colors.white, Color? border}) =>
    BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(kRadius),
      border: Border.all(color: border ?? AppColors.line, width: 1.5),
      boxShadow: const [
        BoxShadow(
          color: Color(0x14000000),
          blurRadius: 10,
          offset: Offset(0, 4),
        ),
      ],
    );
