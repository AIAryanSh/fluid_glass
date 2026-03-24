import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/glass_provider.dart';

class GlassSettingsPanel extends StatefulWidget {
  const GlassSettingsPanel({super.key});
  @override State<GlassSettingsPanel> createState() => _State();
}

class _State extends State<GlassSettingsPanel> with SingleTickerProviderStateMixin {
  bool _expanded = false;
  late final AnimationController _ctrl = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 380));
  late final Animation<double> _anim = CurvedAnimation(
    parent: _ctrl, curve: Curves.easeOutCubic);

  @override void dispose() { _ctrl.dispose(); super.dispose(); }

  void _toggle() {
    setState(() => _expanded = !_expanded);
    _expanded ? _ctrl.forward() : _ctrl.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<GlassProvider>();
    final s = p.state;

    return Positioned(
      bottom: 0, left: 0, right: 0,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        // Toggle tab
        GestureDetector(
          onTap: _toggle,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.65),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              border: Border.all(color: Colors.white.withOpacity(0.15)),
            ),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(_expanded ? Icons.expand_more : Icons.tune,
                color: Colors.white70, size: 18),
              const SizedBox(width: 8),
              Text(_expanded ? 'Close Settings' : 'Glass Settings',
                style: const TextStyle(color: Colors.white70, fontSize: 13, letterSpacing: 0.8)),
            ]),
          ),
        ),

        // Expandable sliders
        SizeTransition(
          sizeFactor: _anim,
          child: Container(
            color: Colors.black.withOpacity(0.80),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              child: Column(children: [
                _Slider('Blur',        s.blurIntensity,       0, 4,   p.setBlurIntensity),
                _Slider('Distortion',  s.distortionStrength,  0, 2,   p.setDistortionStrength),
                _Slider('Aberration',  s.aberrationStrength,  0, 8,   p.setAberrationStrength),
                _Slider('Tint',        s.tint,               .5, 1,   p.setTint),
                _Slider('Edge Glow',   s.edgeGlow,            0, 2,   p.setEdgeGlow),
                _Slider('Radius',      s.cornerRadius,        0, 80,  p.setCornerRadius),
                _Slider('Width',       s.size.width,        100, 360, p.setGlassWidth),
                _Slider('Height',      s.size.height,        80, 280, p.setGlassHeight),
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: p.resetDefaults,
                  icon: const Icon(Icons.refresh, color: Colors.white60, size: 16),
                  label: const Text('Reset', style: TextStyle(color: Colors.white60)),
                ),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}

class _Slider extends StatelessWidget {
  const _Slider(this.label, this.value, this.min, this.max, this.onChanged);
  final String label;
  final double value, min, max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(children: [
      SizedBox(width: 88,
        child: Text(label, style: const TextStyle(color: Colors.white60, fontSize: 12))),
      Expanded(
        child: SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 2,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
            activeTrackColor: Colors.white60,
            inactiveTrackColor: Colors.white24,
            thumbColor: Colors.white,
            overlayColor: Colors.white12,
          ),
          child: Slider(value: value.clamp(min, max), min: min, max: max, onChanged: onChanged),
        ),
      ),
      SizedBox(width: 36,
        child: Text(value.toStringAsFixed(1), textAlign: TextAlign.right,
          style: const TextStyle(color: Colors.white38, fontSize: 11, fontFamily: 'monospace'))),
    ]),
  );
}