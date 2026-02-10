import 'package:flutter/material.dart';
import 'package:shader_samples/core/extension.dart';
import 'package:shader_samples/shaders/ripple_shader.dart';

class RippleSample extends StatelessWidget {
  const RippleSample({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Ripple Sample')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: RippleShader(
                trigger: ValueKey('ripple'),
                child: Image.asset('assets/images/ready_or_not.jpeg', fit: BoxFit.cover),
              ).roundedEllipseCorner(24),
            ),
            const SizedBox(height: 16),
            Text('Tap to trigger ripple effect', style: context.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
