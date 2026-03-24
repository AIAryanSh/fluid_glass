import 'dart:ui' as ui;

import 'package:fluid_glass/presentation/providers/glass_state.dart';
import 'package:flutter/material.dart';

class LiquidGlassPainter extends CustomPainter {
  const LiquidGlassPainter({
    required this.shader,
    required this.backgroundImage,
    required this.glassState,
    required this.canvasSize,
  });

  final ui.FragmentShader shader;
  final ui.Image           backgroundImage;
  final GlassState         glassState;
  final Size               canvasSize;

  @override
  void paint(Canvas canvas, Size size) {
    shader
      ..setFloat(0, size.width)
      ..setFloat(1, size.height)
      ..setFloat(2, glassState.center.dx)
      ..setFloat(3, glassState.center.dy)
      ..setFloat(4, glassState.halfSize.dx)
      ..setFloat(5, glassState.halfSize.dy)
      ..setFloat(6, glassState.cornerRadius)
      ..setFloat(7, glassState.blurIntensity)
      ..setFloat(8, glassState.distortionStrength)
      ..setFloat(9, glassState.aberrationStrength)
      ..setFloat(10, glassState.tint)
      ..setFloat(11, glassState.edgeGlow)
      ..setImageSampler(0, backgroundImage);

    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..shader = shader,
    );
  }

  @override
  bool shouldRepaint(LiquidGlassPainter old) =>
      old.glassState       != glassState ||
      old.backgroundImage  != backgroundImage ||
      old.canvasSize       != canvasSize;
}
