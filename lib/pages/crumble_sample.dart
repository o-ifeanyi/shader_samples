import 'package:flutter/material.dart';
import 'package:shader_samples/core/extension.dart';
import 'package:shader_samples/shaders/crumble_shader.dart';

class CrumbleSample extends StatelessWidget {
  const CrumbleSample({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Crumble Sample')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: CrumbleShader(
                trigger: ValueKey('crumble'),
                child: Image.asset('assets/images/ready_or_not.jpeg', fit: BoxFit.cover),
              ).roundedEllipseCorner(24),
            ),
            const SizedBox(height: 16),
            Text('Tap the image to toggle crumble effect', style: context.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
