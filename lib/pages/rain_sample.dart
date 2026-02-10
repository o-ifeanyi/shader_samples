import 'package:flutter/material.dart';
import 'package:shader_samples/core/extension.dart';
import 'package:shader_samples/shaders/rain_shader.dart';

class RainSample extends StatelessWidget {
  const RainSample({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Rain Sample')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: RainShader(
                trigger: ValueKey('rain'),
                child: Image.asset('assets/images/ready_or_not.jpeg', fit: BoxFit.cover),
              ).roundedEllipseCorner(24),
            ),
            const SizedBox(height: 16),
            Text('Rain on glass', style: context.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
