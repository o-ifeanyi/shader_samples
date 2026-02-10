import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_shaders/flutter_shaders.dart';

const _sparksDuration = 60;

class SparksShader extends StatefulWidget {
  const SparksShader({super.key});

  @override
  SparksShaderState createState() => SparksShaderState();
}

class SparksShaderState extends State<SparksShader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final _shaderAsset = 'assets/shaders/sparks.frag';
  Size _size = Size.zero;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: _sparksDuration),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _size = Size(constraints.maxWidth, constraints.maxHeight);

        return AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return ShaderBuilder((context, shader, child) {
              return CustomPaint(
                size: _size,
                painter: SparksShaderPainter(
                  shader: shader,
                  time: _controller.value * _sparksDuration,
                  resolution: _size,
                ),
              );
            }, assetKey: _shaderAsset);
          },
        );
      },
    );
  }
}

class SparksShaderPainter extends CustomPainter {
  SparksShaderPainter({
    required this.shader,
    required this.time,
    required this.resolution,
  });
  final ui.FragmentShader shader;
  final double time;
  final Size resolution;

  @override
  void paint(Canvas canvas, Size size) {
    shader
      ..setFloat(0, resolution.width) // iResolution.x
      ..setFloat(1, resolution.height) // iResolution.y
      ..setFloat(2, time); // iTime

    final paint = Paint()..shader = shader;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
  }

  @override
  bool shouldRepaint(covariant SparksShaderPainter oldDelegate) {
    return time != oldDelegate.time || resolution != oldDelegate.resolution;
  }
}
