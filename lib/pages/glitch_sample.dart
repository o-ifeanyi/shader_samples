import 'package:flutter/material.dart';
import 'package:shader_samples/core/extension.dart';
import 'package:shader_samples/shaders/glitch_shader.dart';

class GlitchSample extends StatelessWidget {
  const GlitchSample({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Glitch Sample')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: GlitchShader(
                trigger: ValueKey('glitch'),
                child: Image.asset('assets/images/ready_or_not.jpeg', fit: BoxFit.cover),
              ).roundedEllipseCorner(24),
            ),
            const SizedBox(height: 16),
            Text(
              'Tap/drag horizontally to increase/reduce glitch effect',
              style: context.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
