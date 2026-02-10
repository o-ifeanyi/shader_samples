import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_shaders/flutter_shaders.dart';
import 'package:shader_samples/core/extension.dart';

class LiquidGlassShader extends StatefulWidget {
  const LiquidGlassShader({required this.child, required this.trigger, super.key});
  final Widget child;
  final ValueKey trigger;

  @override
  LiquidGlassShaderState createState() => LiquidGlassShaderState();
}

class LiquidGlassShaderState extends State<LiquidGlassShader> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final _shaderAsset = 'assets/shaders/liquid_glass.frag';
  final _repaintBoundaryKey = GlobalKey();
  Size _size = Size.zero;

  ui.FragmentProgram? _fragmentProgram;
  Offset _pointerPosition = Offset.zero;
  ui.Image? _widgetImage;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 1))..repeat();
    _loadShader();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _captureWidget();
    });
  }

  @override
  void didUpdateWidget(covariant LiquidGlassShader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trigger.value != widget.trigger.value) {
      Future.delayed(const Duration(milliseconds: 200)).then((_) {
        _captureWidget();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadShader() async {
    _fragmentProgram = await ui.FragmentProgram.fromAsset(_shaderAsset);
    setState(() {});
  }

  Future<void> _captureWidget() async {
    try {
      final boundary =
          _repaintBoundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;

      if (boundary == null) {
        return;
      }

      if (boundary.debugNeedsPaint) {
        await Future.delayed(const Duration(milliseconds: 20));
        if (boundary.debugNeedsPaint) {
          WidgetsBinding.instance.addPostFrameCallback((_) => _captureWidget());
          return;
        }
      }

      if (!mounted) return;

      final pixelRatio = MediaQuery.of(context).devicePixelRatio.clamp(1.0, 3.0);
      final image = await boundary.toImage(pixelRatio: pixelRatio);
      if (mounted) {
        setState(() {
          _widgetImage?.dispose();
          _widgetImage = image;
        });
      } else {
        image.dispose();
      }
    } catch (e) {
      debugPrint('Error capturing widget: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final renderShader = _fragmentProgram != null && _widgetImage != null;

    return Stack(
      children: [
        Positioned(
          left: -context.screenSize.width * 1.5,
          child: RepaintBoundary(
            key: _repaintBoundaryKey,
            child: SizedBox(width: _size.width, height: _size.height, child: widget.child),
          ),
        ),
        MouseRegion(
          onHover: (event) {
            if (renderShader) {
              setState(() => _pointerPosition = event.localPosition);
            }
          },
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onPanUpdate: (details) {
              if (renderShader) {
                setState(() => _pointerPosition = details.localPosition);
              }
            },
            child: LayoutBuilder(
              builder: (context, constraints) {
                _size = Size(constraints.maxWidth, constraints.maxHeight);

                return AnimatedSwitcher(
                  switchInCurve: Curves.easeInOut,
                  switchOutCurve: Curves.easeInOut,
                  duration: const Duration(milliseconds: 500),
                  transitionBuilder: (child, animation) {
                    return FadeTransition(opacity: animation, child: child);
                  },
                  child:
                      renderShader
                          ? AnimatedBuilder(
                            animation: _controller,
                            builder: (context, _) {
                              return ShaderBuilder((context, shader, child) {
                                return CustomPaint(
                                  size: _size,
                                  painter: RoundedBoxPainter(
                                    shader: shader,
                                    image: _widgetImage!,
                                    time: _controller.value,
                                    resolution: _size,
                                    mouse: _pointerPosition,
                                  ),
                                );
                              }, assetKey: _shaderAsset);
                            },
                          )
                          : SizedBox(height: constraints.maxHeight, width: constraints.maxWidth),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class RoundedBoxPainter extends CustomPainter {
  RoundedBoxPainter({
    required this.shader,
    required this.image,
    required this.time,
    required this.resolution,
    required this.mouse,
  });
  final ui.FragmentShader shader;
  final ui.Image image;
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
      // ..setFloat(4, time) // iTime
      ..setImageSampler(0, image); // iChannel0

    final paint = Paint()..shader = shader;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
  }

  @override
  bool shouldRepaint(covariant RoundedBoxPainter oldDelegate) {
    return time != oldDelegate.time ||
        mouse != oldDelegate.mouse ||
        resolution != oldDelegate.resolution ||
        image != oldDelegate.image;
  }
}
