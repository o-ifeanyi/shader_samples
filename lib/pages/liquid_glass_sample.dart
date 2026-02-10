import 'package:flutter/material.dart';
import 'package:shader_samples/core/extension.dart';
import 'package:shader_samples/shaders/liquid_glass_shader.dart';

class LiquidGlassSample extends StatelessWidget {
  const LiquidGlassSample({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Liquid Glass Sample')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: LiquidGlassShader(
                trigger: ValueKey('liquid_glass'),
                child: Image.asset('assets/images/ready_or_not.jpeg', fit: BoxFit.cover),
              ).roundedEllipseCorner(24),
            ),
            const SizedBox(height: 16),
            Text('Drag glass to see effect', style: context.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
