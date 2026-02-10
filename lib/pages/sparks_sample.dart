import 'package:flutter/material.dart';
import 'package:shader_samples/core/extension.dart';
import 'package:shader_samples/shaders/sparks_shader.dart';

class SparksSample extends StatelessWidget {
  const SparksSample({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Sparks Sample')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(child: const SparksShader().roundedEllipseCorner(24)),
            const SizedBox(height: 16),
            Text('Sparks', style: context.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
