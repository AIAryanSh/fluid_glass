import 'package:flutter/material.dart';
import 'glass_state.dart';

/// ChangeNotifier owning the glass panel state.
/// Handles drag gestures and all parameter mutations.
class GlassProvider extends ChangeNotifier {
  late GlassState _state;
  Size   _screen            = Size.zero;
  Offset _dragStart         = Offset.zero;
  Offset _posAtDragStart    = Offset.zero;

  GlassState get state => _state;

  /// Call once after first layout.
  void initialize(Size screen) {
    if (_screen == screen) return;
    _screen = screen;
    _state  = GlassState.initial(screen);
    notifyListeners();
  }

  // ── Drag ──────────────────────────────────────────────────────────────────

  void onDragStart(DragStartDetails d) {
    _dragStart      = d.globalPosition;
    _posAtDragStart = _state.position;
    _state = _state.copyWith(isDragging: true);
    notifyListeners();
  }

  void onDragUpdate(DragUpdateDetails d) {
    final newPos = _clamp(_posAtDragStart + (d.globalPosition - _dragStart));
    _state = _state.copyWith(position: newPos);
    notifyListeners();
  }

  void onDragEnd(DragEndDetails _) {
    _state = _state.copyWith(isDragging: false);
    notifyListeners();
  }

  Offset _clamp(Offset p) {
    const m = 20.0;
    return Offset(
      p.dx.clamp(m, _screen.width  - _state.size.width  - m),
      p.dy.clamp(m, _screen.height - _state.size.height - m),
    );
  }

  // ── Parameter setters ─────────────────────────────────────────────────────

  void setBlurIntensity(double v)       { _set(_state.copyWith(blurIntensity: v)); }
  void setDistortionStrength(double v)  { _set(_state.copyWith(distortionStrength: v)); }
  void setAberrationStrength(double v)  { _set(_state.copyWith(aberrationStrength: v)); }
  void setTint(double v)                { _set(_state.copyWith(tint: v)); }
  void setEdgeGlow(double v)            { _set(_state.copyWith(edgeGlow: v)); }
  void setCornerRadius(double v)        { _set(_state.copyWith(cornerRadius: v)); }
  void setGlassWidth(double v)          { _set(_state.copyWith(size: Size(v, _state.size.height))); }
  void setGlassHeight(double v)         { _set(_state.copyWith(size: Size(_state.size.width, v))); }
  void resetDefaults()                  { _set(GlassState.initial(_screen)); }

  void _set(GlassState s) { _state = s; notifyListeners(); }
}