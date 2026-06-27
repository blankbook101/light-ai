import 'package:flutter/material.dart';

/// Ported 1:1 from the original web mockup's `:root[data-theme]` CSS variables.
/// Keep this file as the single source of truth for color tokens so the
/// Flutter app and the original HTML reference never visually drift apart.
@immutable
class LightColors extends ThemeExtension<LightColors> {
  final Color bg1, bg2, bg3;
  final Color surface, surfaceStrong, surfaceHover;
  final Color border, borderSoft;
  final Color text1, text2, text3;
  final Color accentFrom, accentTo, accentSolid;
  final Color statusReady, statusLoading;
  final Color orb1, orb2, orb3;

  const LightColors({
    required this.bg1,
    required this.bg2,
    required this.bg3,
    required this.surface,
    required this.surfaceStrong,
    required this.surfaceHover,
    required this.border,
    required this.borderSoft,
    required this.text1,
    required this.text2,
    required this.text3,
    required this.accentFrom,
    required this.accentTo,
    required this.accentSolid,
    required this.statusReady,
    required this.statusLoading,
    required this.orb1,
    required this.orb2,
    required this.orb3,
  });

  static const light = LightColors(
    bg1: Color(0xFFEAF2FF),
    bg2: Color(0xFFFFFFFF),
    bg3: Color(0xFFF5F9FF),
    surface: Color(0x9EFFFFFF), // rgba(255,255,255,.62)
    surfaceStrong: Color(0xDBFFFFFF), // .86
    surfaceHover: Color(0xF0FFFFFF), // .94
    border: Color(0xBFFFFFFF), // .75
    borderSoft: Color(0x2E6E87B4), // rgba(110,135,180,.18)
    text1: Color(0xFF1B2333),
    text2: Color(0xFF5C6780),
    text3: Color(0xFF8993A8),
    accentFrom: Color(0xFF4C78E6),
    accentTo: Color(0xFF6FA0F5),
    accentSolid: Color(0xFF3E66D6),
    statusReady: Color(0xFF2BB58A),
    statusLoading: Color(0xFFE0A23E),
    orb1: Color(0x8C82AAFF), // rgba(130,170,255,.55)
    orb2: Color(0x6BCDB9FF), // rgba(205,185,255,.42)
    orb3: Color(0x6696E1FF), // rgba(150,225,255,.40)
  );

  static const dark = LightColors(
    bg1: Color(0xFF0A0E1C),
    bg2: Color(0xFF121A33),
    bg3: Color(0xFF0D1326),
    surface: Color(0x0BFFFFFF), // rgba(255,255,255,.045)
    surfaceStrong: Color(0x16FFFFFF), // .085
    surfaceHover: Color(0x1FFFFFFF), // .12
    border: Color(0x17FFFFFF), // .09
    borderSoft: Color(0x0FFFFFFF), // .06
    text1: Color(0xFFE8ECF8),
    text2: Color(0xFF9AA2BD),
    text3: Color(0xFF6C7593),
    accentFrom: Color(0xFF5E7DF0),
    accentTo: Color(0xFF8C7CF3),
    accentSolid: Color(0xFF5670E3),
    statusReady: Color(0xFF4FD1BC),
    statusLoading: Color(0xFFE3B05E),
    orb1: Color(0x615AAAD7), // rgba(90,110,215,.38)
    orb2: Color(0x51785AD0), // rgba(120,90,205,.32)
    orb3: Color(0x4737A5B4), // rgba(55,165,180,.28)
  );

  LinearGradient get accentGradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [accentFrom, accentTo],
      );

  @override
  LightColors copyWith() => this;

  @override
  LightColors lerp(ThemeExtension<LightColors>? other, double t) {
    if (other is! LightColors) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return LightColors(
      bg1: c(bg1, other.bg1),
      bg2: c(bg2, other.bg2),
      bg3: c(bg3, other.bg3),
      surface: c(surface, other.surface),
      surfaceStrong: c(surfaceStrong, other.surfaceStrong),
      surfaceHover: c(surfaceHover, other.surfaceHover),
      border: c(border, other.border),
      borderSoft: c(borderSoft, other.borderSoft),
      text1: c(text1, other.text1),
      text2: c(text2, other.text2),
      text3: c(text3, other.text3),
      accentFrom: c(accentFrom, other.accentFrom),
      accentTo: c(accentTo, other.accentTo),
      accentSolid: c(accentSolid, other.accentSolid),
      statusReady: c(statusReady, other.statusReady),
      statusLoading: c(statusLoading, other.statusLoading),
      orb1: c(orb1, other.orb1),
      orb2: c(orb2, other.orb2),
      orb3: c(orb3, other.orb3),
    );
  }
}

/// Spacing / radius tokens, ported from `--radius-lg/md/sm`.
class LightRadii {
  static const lg = 22.0;
  static const md = 16.0;
  static const sm = 10.0;
}

/// Ported from `--ease: cubic-bezier(.22,.61,.36,1)`.
const Curve lightEase = Cubic(0.22, 0.61, 0.36, 1);
