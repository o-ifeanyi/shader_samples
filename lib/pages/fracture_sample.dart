import 'package:flutter/material.dart';
import 'package:shader_samples/core/extension.dart';
import 'package:shader_samples/shaders/fracture_shader.dart';

class FractureSample extends StatelessWidget {
  const FractureSample({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Fracture Sample')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(child: const FractureShader().roundedEllipseCorner(24)),
            const SizedBox(height: 16),
            Text('Drag to rotate the view', style: context.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
