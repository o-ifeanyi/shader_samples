import 'package:flutter/material.dart';
import 'package:shader_samples/core/extension.dart';
import 'package:shader_samples/shaders/electron_shader.dart';

class ElectronSample extends StatelessWidget {
  const ElectronSample({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Electron Sample')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(child: const ElectronShader().roundedEllipseCorner(24)),
            const SizedBox(height: 16),
            Text('Drag to rotate (x) and zoom (y)', style: context.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
