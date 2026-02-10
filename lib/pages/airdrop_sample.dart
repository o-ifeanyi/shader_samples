import 'package:flutter/material.dart';
import 'package:shader_samples/core/extension.dart';
import 'package:shader_samples/shaders/airdrop_shader.dart';

class AirdropSample extends StatelessWidget {
  const AirdropSample({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Airdrop Sample')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: AirdropShader(
                trigger: ValueKey('airdrop'),
                child: Image.asset('assets/images/ready_or_not.jpeg', fit: BoxFit.cover),
              ).roundedEllipseCorner(24),
            ),
            const SizedBox(height: 16),
            Text('Tap to trigger airdrop effect', style: context.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
