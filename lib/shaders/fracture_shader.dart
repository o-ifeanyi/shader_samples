import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_shaders/flutter_shaders.dart';

const _fractureDuration = 6;

class FractureShader extends StatefulWidget {
  const FractureShader({super.key});

  @override
  FractureShaderState createState() => FractureShaderState();
}

class FractureShaderState extends State<FractureShader> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final _shaderAsset = 'assets/shaders/fracture.frag';
  Size _size = Size.zero;
  Offset _mousePosition = Offset.zero;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: _fractureDuration),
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
      behavior: HitTestBehavior.translucent,
      onTapDown: (details) {
        setState(() => _mousePosition = details.localPosition);
      },
      onPanUpdate: (details) {
        setState(() => _mousePosition = details.localPosition);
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
                  painter: FractureShaderPainter(
                    shader: shader,
                    time: _controller.value * _fractureDuration,
                    resolution: _size,
                    mouse: _mousePosition,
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

class FractureShaderPainter extends CustomPainter {
  FractureShaderPainter({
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
      ..setFloat(2, mouse.dx) // iTime
      ..setFloat(3, mouse.dy) // iMouse.x
      ..setFloat(4, time); // iMouse.y

    final paint = Paint()..shader = shader;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
  }

  @override
  bool shouldRepaint(covariant FractureShaderPainter oldDelegate) {
    return time != oldDelegate.time ||
        mouse != oldDelegate.mouse ||
        resolution != oldDelegate.resolution;
  }
}
