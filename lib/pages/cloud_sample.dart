import 'package:flutter/material.dart';
import 'package:shader_samples/core/extension.dart';
import 'package:shader_samples/shaders/cloud_shader.dart';

class CloudSample extends StatelessWidget {
  const CloudSample({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Cloud Sample')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(child: const CloudShader().roundedEllipseCorner(24)),
            const SizedBox(height: 16),
            Text('Cloud', style: context.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
