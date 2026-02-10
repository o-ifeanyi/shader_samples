import 'package:flutter/material.dart';
import 'package:shader_samples/core/extension.dart';
import 'package:shader_samples/shaders/light_shader.dart';

class LightSample extends StatelessWidget {
  const LightSample({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Light Sample')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(child: const LightShader().roundedEllipseCorner(24)),
            const SizedBox(height: 16),
            Text('Light', style: context.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
