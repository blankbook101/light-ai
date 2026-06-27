import 'dart:ui';

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// Three soft blurred circles drifting slowly behind the UI — the visual
/// signature of the original mockup's `.orb` elements. Disabled entirely
/// when the OS-level "reduce motion" accessibility setting is on.
class AmbientOrbs extends StatefulWidget {
  const AmbientOrbs({super.key});

  @override
  State<AmbientOrbs> createState() => _AmbientOrbsState();
}

class _AmbientOrbsState extends State<AmbientOrbs>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(seconds: 22))
      ..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final c = context.light;
    final size = MediaQuery.of(context).size;

    return IgnorePointer(
      child: ClipRect(
        child: Stack(
          children: [
            _orb(c.orb1, 520, -180, -120, reduceMotion, 0, size),
            _orb(c.orb2, 420, size.height - 260, -100, reduceMotion, 0.33, size),
            _orb(c.orb3, 300, size.height * 0.42, size.width - 220, reduceMotion, 0.66, size),
          ],
        ),
      ),
    );
  }

  Widget _orb(Color color, double diameter, double top, double left,
      bool reduceMotion, double phase, Size screen) {
    if (reduceMotion) {
      return Positioned(
        top: top,
        left: left,
        child: _blurCircle(color, diameter),
      );
    }
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final t = (_c.value + phase) % 1.0;
        final dx = 30 * (t < 0.5 ? t * 2 : (1 - t) * 2) - 15;
        final dy = -dx;
        return Positioned(
          top: top + dy,
          left: left + dx,
          child: _blurCircle(color, diameter),
        );
      },
    );
  }

  Widget _blurCircle(Color color, double diameter) {
    return ImageFiltered(
      imageFilter: ImageFilter.blur(sigmaX: 70, sigmaY: 70),
      child: Container(
        width: diameter,
        height: diameter,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}
