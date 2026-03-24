import 'package:flutter/material.dart';

/// Immutable snapshot of the glass panel's current config.
class GlassState {
  const GlassState({
    required this.position,
    required this.size,
    required this.cornerRadius,
    required this.blurIntensity,
    required this.distortionStrength,
    required this.aberrationStrength,
    required this.tint,
    required this.edgeGlow,
    this.isDragging = false,
  });

  final Offset position;          // top-left of the panel on screen
  final Size   size;              // full width × height
  final double cornerRadius;
  final double blurIntensity;     // 0 – 4
  final double distortionStrength;// 0 – 2
  final double aberrationStrength;// 0 – 8
  final double tint;              // 0.5 – 1.0  (1 = no darkening)
  final double edgeGlow;          // 0 – 2
  final bool   isDragging;

  factory GlassState.initial(Size screen) => GlassState(
    position:            Offset(screen.width / 2 - 120, screen.height / 2 - 85),
    size:                const Size(240, 170),
    cornerRadius:        28,
    blurIntensity:       1.8,
    distortionStrength:  1.0,
    aberrationStrength:  3.0,
    tint:                0.88,
    edgeGlow:            1.0,
  );

  GlassState copyWith({
    Offset? position, Size? size, double? cornerRadius,
    double? blurIntensity, double? distortionStrength,
    double? aberrationStrength, double? tint,
    double? edgeGlow, bool? isDragging,
  }) => GlassState(
    position:            position            ?? this.position,
    size:                size                ?? this.size,
    cornerRadius:        cornerRadius        ?? this.cornerRadius,
    blurIntensity:       blurIntensity       ?? this.blurIntensity,
    distortionStrength:  distortionStrength  ?? this.distortionStrength,
    aberrationStrength:  aberrationStrength  ?? this.aberrationStrength,
    tint:                tint                ?? this.tint,
    edgeGlow:            edgeGlow            ?? this.edgeGlow,
    isDragging:          isDragging          ?? this.isDragging,
  );

  /// Absolute center — what the shader needs for u_glass_center
  Offset get center   => Offset(position.dx + size.width / 2,
                                position.dy + size.height / 2);

  /// Half-size — what the shader needs for u_glass_size
  Offset get halfSize => Offset(size.width / 2, size.height / 2);
}