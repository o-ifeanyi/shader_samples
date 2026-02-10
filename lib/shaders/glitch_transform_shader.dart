import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_shaders/flutter_shaders.dart';

const _glitchTransformDuration = 30;

class GlitchTransformShader extends StatefulWidget {
  const GlitchTransformShader({super.key});

  @override
  GlitchTransformShaderState createState() => GlitchTransformShaderState();
}

class GlitchTransformShaderState extends State<GlitchTransformShader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final _shaderAsset = 'assets/shaders/glitch_transform.frag';
  Size _size = Size.zero;
  Offset? _mousePosition;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: _glitchTransformDuration),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanUpdate: (details) {
        setState(() => _mousePosition = details.localPosition);
      },
      onPanEnd: (_) {
        setState(() => _mousePosition = null);
      },
      onTapDown: (details) {
        setState(() => _mousePosition = details.localPosition);
      },
      onTapUp: (_) {
        setState(() => _mousePosition = null);
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          _size = Size(constraints.maxWidth, constraints.maxHeight);

          return AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return ShaderBuilder((context, shader, child) {
                return CustomPaint(
                  size: _size,
                  painter: GlitchTransformShaderPainter(
                    shader: shader,
                    time: _controller.value * _glitchTransformDuration,
                    resolution: _size,
                    mouse: _mousePosition ?? Offset.zero,
                  ),
                );
              }, assetKey: _shaderAsset);
            },
          );
        },
      ),
    );
  }
}

class GlitchTransformShaderPainter extends CustomPainter {
  GlitchTransformShaderPainter({
    required this.shader,
    required this.time,
    required this.resolution,
    required this.mouse,
  });
  final ui.FragmentShader shader;
  final double time;
  final Size resolution;
  final Offset mouse;

  @override
  void paint(Canvas canvas, Size size) {
    shader
      ..setFloat(0, resolution.width) // iResolution.x
      ..setFloat(1, resolution.height) // iResolution.y
      ..setFloat(2, mouse.dx) // iMouse.x
      ..setFloat(3, mouse.dy) // iMouse.y
      ..setFloat(4, time); // iTime

    final paint = Paint()..shader = shader;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
  }

  @override
  bool shouldRepaint(covariant GlitchTransformShaderPainter oldDelegate) {
    return time != oldDelegate.time ||
        mouse != oldDelegate.mouse ||
        resolution != oldDelegate.resolution;
  }
}
