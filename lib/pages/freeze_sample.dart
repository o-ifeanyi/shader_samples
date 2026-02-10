import 'package:flutter/material.dart';
import 'package:shader_samples/core/extension.dart';
import 'package:shader_samples/shaders/freeze_shader.dart';

class FreezeSample extends StatelessWidget {
  const FreezeSample({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Freeze Sample')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: FreezeShader(
                trigger: ValueKey('freeze'),
                child: Image.asset('assets/images/ready_or_not.jpeg', fit: BoxFit.cover),
              ).roundedEllipseCorner(24),
            ),
            const SizedBox(height: 16),
            Text('Tap the image to toggle freeze effect', style: context.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
