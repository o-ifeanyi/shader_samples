import 'package:flutter/material.dart';
import 'package:shader_samples/core/extension.dart';
import 'package:shader_samples/shaders/fireworks_shader.dart';

class FireworksSample extends StatelessWidget {
  const FireworksSample({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Fireworks Sample')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(child: const FireworksShader().roundedEllipseCorner(24)),
            const SizedBox(height: 16),
            Text('Fireworks', style: context.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
