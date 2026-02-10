import 'package:flutter/material.dart';
import 'package:shader_samples/core/extension.dart';
import 'package:shader_samples/shaders/fire_shader.dart';

class FireSample extends StatelessWidget {
  const FireSample({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Fire Sample')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(child: const FireShader().roundedEllipseCorner(24)),
            const SizedBox(height: 16),
            Text('Drag to rotate the view', style: context.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
