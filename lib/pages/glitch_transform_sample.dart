import 'package:flutter/material.dart';
import 'package:shader_samples/core/extension.dart';
import 'package:shader_samples/shaders/glitch_transform_shader.dart';

class GlitchTransformSample extends StatelessWidget {
  const GlitchTransformSample({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Glitch Transform Sample')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Center(
              child: SizedBox(
                height: context.screenSize.width * 0.8,
                width: context.screenSize.width * 0.8,
                child: const GlitchTransformShader().roundedEllipseCorner(24),
              ),
            ),
            const SizedBox(height: 16),
            Text('Drag to rotate', style: context.textTheme.bodyMedium),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }
}
