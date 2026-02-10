import 'package:flutter/material.dart';
import 'package:shader_samples/core/extension.dart';
import 'package:shader_samples/shaders/liquid_metal_shader.dart';

class LiquidMetalSample extends StatelessWidget {
  const LiquidMetalSample({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Liquid Metal Sample')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/ready_or_not_background.jpeg',
              fit: BoxFit.cover,
            ).roundedEllipseCorner(24),
            LiquidMetalShader(),
          ],
        ),
      ),
    );
  }
}
