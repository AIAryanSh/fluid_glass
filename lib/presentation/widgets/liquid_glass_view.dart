import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/shaders/liquid_glass_painter.dart';
import '../providers/glass_provider.dart';
import '../providers/glass_state.dart';

class LiquidGlassView extends StatelessWidget {
  const LiquidGlassView({
    super.key,
    required this.shader,
    required this.backgroundImage,
  });

  final ui.FragmentShader shader;
  final ui.Image          backgroundImage;

  @override
  Widget build(BuildContext context) {
    final provider = context.read<GlassProvider>();
    final state    = context.watch<GlassProvider>().state;

    return Stack(children: [
      // Fullscreen shader canvas
      Positioned.fill(
        child: CustomPaint(
          painter: LiquidGlassPainter(
            shader:          shader,
            backgroundImage: backgroundImage,
            glassState:      state,
            canvasSize:      MediaQuery.of(context).size,
          ),
        ),
      ),

      // Invisible drag handle over the glass region
      Positioned(
        left:   state.position.dx,
        top:    state.position.dy,
        width:  state.size.width,
        height: state.size.height,
        child: GestureDetector(
          onPanStart:  provider.onDragStart,
          onPanUpdate: provider.onDragUpdate,
          onPanEnd:    provider.onDragEnd,
          child: _GlassOverlay(state: state),
        ),
      ),
    ]);
  }
}

class _GlassOverlay extends StatelessWidget {
  const _GlassOverlay({required this.state});
  final GlassState state;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 150),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(state.cornerRadius),
      border: Border.all(
        color: Colors.white.withOpacity(state.isDragging ? 0.6 : 0.3),
        width: state.isDragging ? 1.5 : 1.0,
      ),
    ),
    child: Center(
      child: AnimatedOpacity(
        opacity: state.isDragging ? 0.0 : 0.5,
        duration: const Duration(milliseconds: 200),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Row(mainAxisSize: MainAxisSize.min,
            children: List.generate(3, (_) => Container(
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: 5, height: 5,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.6),
                shape: BoxShape.circle,
              ),
            )),
          ),
          const SizedBox(height: 6),
          Text('Drag to move',
            style: TextStyle(color: Colors.white.withOpacity(0.7),
              fontSize: 11, fontWeight: FontWeight.w300, letterSpacing: 1.2)),
        ]),
      ),
    ),
  );
}