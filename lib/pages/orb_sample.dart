import 'package:flutter/material.dart';
import 'package:shader_samples/core/extension.dart';
import 'package:shader_samples/shaders/orb_shader.dart';

class OrbSample extends StatelessWidget {
  const OrbSample({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Orb Sample')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Center(
              child: SizedBox(
                height: context.screenSize.width * 0.8,
                width: context.screenSize.width * 0.8,
                child: const OrbShader().roundedEllipseCorner(24),
              ),
            ),
            const SizedBox(height: 160),
          ],
        ),
      ),
    );
  }
}
