import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_shaders/flutter_shaders.dart';

const _fireworksDuration = 60;

class FireworksShader extends StatefulWidget {
  const FireworksShader({super.key});

  @override
  FireworksShaderState createState() => FireworksShaderState();
}

class FireworksShaderState extends State<FireworksShader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final _shaderAsset = 'assets/shaders/fireworks.frag';
  Size _size = Size.zero;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: _fireworksDuration),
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
                painter: FireworksShaderPainter(
                  shader: shader,
                  time: _controller.value * _fireworksDuration,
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

class FireworksShaderPainter extends CustomPainter {
  FireworksShaderPainter({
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
  bool shouldRepaint(covariant FireworksShaderPainter oldDelegate) {
    return time != oldDelegate.time || resolution != oldDelegate.resolution;
  }
}
