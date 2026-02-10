import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_shaders/flutter_shaders.dart';
import 'package:shader_samples/core/extension.dart';

class CrumbleShader extends StatefulWidget {
  const CrumbleShader({
    required this.child,
    required this.trigger,
    this.particlesInRow = 80,
    this.particlesInColumn = 120,
    this.particleLifetime = 0.6,
    this.fadeOutDuration = 0.3,
    this.particleSpeed = 0.8,
    super.key,
  });
  final Widget child;
  final ValueKey trigger;
  final double particlesInRow;
  final double particlesInColumn;
  final double particleLifetime;
  final double fadeOutDuration;
  final double particleSpeed;

  @override
  CrumbleShaderState createState() => CrumbleShaderState();
}

class CrumbleShaderState extends State<CrumbleShader> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final _shaderAsset = 'assets/shaders/crumble.frag';
  final _repaintBoundaryKey = GlobalKey();
  Size _size = Size.zero;

  ui.FragmentProgram? _fragmentProgram;
  ui.Image? _widgetImage;
  bool _isCrumbling = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 2000));
    _loadShader();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _captureWidget();
    });
  }

  @override
  void didUpdateWidget(covariant CrumbleShader oldWidget) {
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

  void _toggleCrumble() {
    setState(() {
      _isCrumbling = !_isCrumbling;
      if (_isCrumbling) {
        _controller.forward(from: 0);
      } else {
        _controller.reverse();
      }
    });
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
        GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: _toggleCrumble,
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
                                painter: CrumbleShaderPainter(
                                  shader: shader,
                                  image: _widgetImage!,
                                  animationValue: _controller.value,
                                  resolution: _size,
                                  particlesInRow: widget.particlesInRow,
                                  particlesInColumn: widget.particlesInColumn,
                                  particleLifetime: widget.particleLifetime,
                                  fadeOutDuration: widget.fadeOutDuration,
                                  particleSpeed: widget.particleSpeed,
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
      ],
    );
  }
}

class CrumbleShaderPainter extends CustomPainter {
  CrumbleShaderPainter({
    required this.shader,
    required this.image,
    required this.animationValue,
    required this.resolution,
    required this.particlesInRow,
    required this.particlesInColumn,
    required this.particleLifetime,
    required this.fadeOutDuration,
    required this.particleSpeed,
  });
  final ui.FragmentShader shader;
  final ui.Image image;
  final double animationValue;
  final Size resolution;
  final double particlesInRow;
  final double particlesInColumn;
  final double particleLifetime;
  final double fadeOutDuration;
  final double particleSpeed;

  @override
  void paint(Canvas canvas, Size size) {
    shader
      ..setFloat(0, animationValue) // animationValue
      ..setFloat(1, particleLifetime) // particleLifetime
      ..setFloat(2, fadeOutDuration) // fadeOutDuration
      ..setFloat(3, particlesInRow) // particlesInRow
      ..setFloat(4, particlesInColumn) // particlesInColumn
      ..setFloat(5, particleSpeed) // particleSpeed
      ..setFloat(6, resolution.width) // uSize.x
      ..setFloat(7, resolution.height) // uSize.y
      ..setImageSampler(0, image); // uImageTexture

    final paint = Paint()..shader = shader;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
  }

  @override
  bool shouldRepaint(covariant CrumbleShaderPainter oldDelegate) {
    return animationValue != oldDelegate.animationValue ||
        resolution != oldDelegate.resolution ||
        image != oldDelegate.image ||
        particlesInRow != oldDelegate.particlesInRow ||
        particlesInColumn != oldDelegate.particlesInColumn ||
        particleLifetime != oldDelegate.particleLifetime ||
        fadeOutDuration != oldDelegate.fadeOutDuration ||
        particleSpeed != oldDelegate.particleSpeed;
  }
}
