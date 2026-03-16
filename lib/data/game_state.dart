import 'package:flutter/material.dart';

class GameState {
  static Color getThemeColor() {
    return const Color(0xFF4A90E2);
  }

  static ThemeData darkTheme() {
    final base = ThemeData.dark();
    final tt = base.textTheme;

    TextStyle spire(TextStyle s) {
      return s.copyWith(
        fontFamily: 'SpireE',
        fontFamilyFallback: const ['SpireC'],
      );
    }

    return base.copyWith(
      colorScheme: ColorScheme.fromSeed(
        seedColor: getThemeColor(),
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: const Color(0xFF05060A),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: TextStyle(
          color: Color(0xFFE1E9FF),
          fontWeight: FontWeight.w500,
          fontSize: 16,
          fontFamily: 'SpireE',
          fontFamilyFallback: ['SpireC'],
        ),
        iconTheme: IconThemeData(color: Color(0xFF8FA3C0)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF101722),
          foregroundColor: getThemeColor(),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            letterSpacing: 2,
            fontFamily: 'SpireE',
            fontFamilyFallback: ['SpireC'],
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
        ),
      ),
      cardTheme: CardTheme(
        color: const Color(0xFF0F1824),
        elevation: 4,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
      ),
      dialogTheme: DialogTheme(
        backgroundColor: const Color(0xFF05060A),
        titleTextStyle: const TextStyle(
          color: Color(0xFFE1E9FF),
          fontSize: 16,
          fontWeight: FontWeight.w500,
          fontFamily: 'SpireE',
          fontFamilyFallback: ['SpireC'],
        ),
        contentTextStyle: const TextStyle(
          color: Color(0xFF8FA3C0),
          fontSize: 13,
          fontFamily: 'SpireE',
          fontFamilyFallback: ['SpireC'],
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
      ),
      textTheme: TextTheme(
        bodyLarge: tt.bodyLarge != null ? spire(tt.bodyLarge!) : null,
        bodyMedium: tt.bodyMedium != null ? spire(tt.bodyMedium!) : null,
        bodySmall: tt.bodySmall != null ? spire(tt.bodySmall!) : null,
        titleLarge: tt.titleLarge != null ? spire(tt.titleLarge!) : null,
        titleMedium: tt.titleMedium != null ? spire(tt.titleMedium!) : null,
        titleSmall: tt.titleSmall != null ? spire(tt.titleSmall!) : null,
        labelLarge: tt.labelLarge != null ? spire(tt.labelLarge!) : null,
        labelMedium: tt.labelMedium != null ? spire(tt.labelMedium!) : null,
        labelSmall: tt.labelSmall != null ? spire(tt.labelSmall!) : null,
        displayLarge: tt.displayLarge != null ? spire(tt.displayLarge!) : null,
        displayMedium:
            tt.displayMedium != null ? spire(tt.displayMedium!) : null,
        displaySmall: tt.displaySmall != null ? spire(tt.displaySmall!) : null,
      ),
    );
  }
}
