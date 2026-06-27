import 'package:flutter/material.dart';
import 'design_tokens.dart';

class LightTheme {
  static ThemeData light() => _build(LightColors.light, Brightness.light);
  static ThemeData dark() => _build(LightColors.dark, Brightness.dark);

  static ThemeData _build(LightColors c, Brightness brightness) {
    final base = ThemeData(
      brightness: brightness,
      scaffoldBackgroundColor: c.bg1,
      fontFamily: 'PlusJakartaSans',
      colorScheme: ColorScheme.fromSeed(
        seedColor: c.accentSolid,
        brightness: brightness,
        primary: c.accentSolid,
        surface: c.bg2,
      ),
      textTheme: TextTheme(
        // Matches `.brand-name` / `.empty-state h1` which use the serif display font.
        displaySmall: TextStyle(
          fontFamily: 'Fraunces',
          fontWeight: FontWeight.w500,
          color: c.text1,
          fontSize: 32,
          letterSpacing: 0.2,
        ),
        bodyLarge: TextStyle(color: c.text1, fontSize: 14.5, height: 1.5),
        bodyMedium: TextStyle(color: c.text2, fontSize: 13.5),
        bodySmall: TextStyle(color: c.text3, fontSize: 11),
      ),
      dividerColor: c.borderSoft,
      iconTheme: IconThemeData(color: c.text2),
    );
    return base.copyWith(extensions: [c]);
  }
}

extension LightThemeAccess on BuildContext {
  LightColors get light => Theme.of(this).extension<LightColors>()!;
}
