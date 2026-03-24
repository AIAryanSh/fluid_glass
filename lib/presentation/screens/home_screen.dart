import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers/glass_provider.dart';
import '../widgets/liquid_glass_view.dart';
import '../widgets/glass_settings_panel.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  ui.FragmentShader? _shader;
  ui.Image?          _bgImage;
  String?            _error;
  bool               _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    try {
      final program = await ui.FragmentProgram.fromAsset('shaders/liquid_glass.frag');
      final shader  = program.fragmentShader();

      final bytes = await rootBundle.load('assets/images/background.jpg');
      final codec = await ui.instantiateImageCodec(bytes.buffer.asUint8List());
      final frame = await codec.getNextFrame();

      if (mounted) setState(() { _shader = shader; _bgImage = frame.image; _loading = false; });
    } catch (e) {
      if (mounted) setState(() { _error = e.toString(); _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(builder: (context, constraints) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          context.read<GlassProvider>().initialize(
            Size(constraints.maxWidth, constraints.maxHeight),
          );
        });

        if (_loading) return const Center(child: CircularProgressIndicator());
        if (_error != null) return Center(child: Text(_error!, style: const TextStyle(color: Colors.red)));

        return Stack(children: [
          Positioned.fill(
            child: LiquidGlassView(shader: _shader!, backgroundImage: _bgImage!),
          ),
          GlassSettingsPanel(),
          Positioned(
            top: 0, left: 0, right: 0,
            child: _TopBar(),
          ),
        ]);
      }),
    );
  }
}

class _TopBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [Colors.black.withOpacity(0.5), Colors.transparent],
      ),
    ),
    child: SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(children: [
          const Text('fluid_glass',
            style: TextStyle(color: Colors.white, fontSize: 18,
              fontWeight: FontWeight.w200, letterSpacing: 3)),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white24),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text('GPU Shader',
              style: TextStyle(color: Colors.white54, fontSize: 10, letterSpacing: 1)),
          ),
        ]),
      ),
    ),
  );
}