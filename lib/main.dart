import 'package:flutter/material.dart';
import 'package:shader_samples/core/extension.dart';

import 'pages/pages.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  @override
  void initState() {
    super.initState();
    // Precache images after the first frame is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _precacheImages(context);
    });
  }

  Future<void> _precacheImages(BuildContext context) async {
    final imagePaths = [
      'assets/images/ready_or_not_background.jpeg',
      'assets/images/ready_or_not.jpeg',
      'assets/images/ready_or_not_liquid.png',
    ];

    for (final imagePath in imagePaths) {
      await precacheImage(AssetImage(imagePath), context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      routes: {
        Routes.airdrop.name: (_) => const AirdropSample(),
        Routes.cloud.name: (_) => const CloudSample(),
        Routes.crumble.name: (_) => const CrumbleSample(),
        Routes.electron.name: (_) => const ElectronSample(),
        Routes.fire.name: (_) => const FireSample(),
        Routes.fireworks.name: (_) => const FireworksSample(),
        Routes.fracture.name: (_) => const FractureSample(),
        Routes.freeze.name: (_) => const FreezeSample(),
        Routes.glitch.name: (_) => const GlitchSample(),
        Routes.glitchtransform.name: (_) => const GlitchTransformSample(),
        Routes.light.name: (_) => const LightSample(),
        Routes.liquidglass.name: (_) => const LiquidGlassSample(),
        Routes.liquidmetal.name: (_) => const LiquidMetalSample(),
        Routes.orb.name: (_) => const OrbSample(),
        Routes.rain.name: (_) => const RainSample(),
        Routes.ripple.name: (_) => const RippleSample(),
        Routes.sparks.name: (_) => const SparksSample(),
      },
      home: const HomePage(),
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Shader Samples (${Routes.values.length})')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          spacing: 16,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children:
              Routes.values.map((route) {
                return GestureDetector(
                  onTap: () => Navigator.of(context).pushNamed(route.name),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: context.colorScheme.surfaceContainerHigh),
                    child: Row(
                      children: [
                        Expanded(child: Text('${route.name} sample')),
                        Icon(Icons.keyboard_arrow_right_rounded),
                      ],
                    ),
                  ).roundedEllipseCorner(12),
                );
              }).toList(),
        ),
      ),
    );
  }
}

enum Routes {
  airdrop,
  cloud,
  crumble,
  electron,
  fire,
  fireworks,
  fracture,
  freeze,
  glitch,
  glitchtransform,
  light,
  liquidglass,
  liquidmetal,
  orb,
  rain,
  ripple,
  sparks,
}
