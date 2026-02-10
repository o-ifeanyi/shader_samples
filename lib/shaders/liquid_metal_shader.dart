import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_shaders/flutter_shaders.dart';

class LiquidMetalShader extends StatefulWidget {
  const LiquidMetalShader({super.key});

  @override
  LiquidMetalShaderState createState() => LiquidMetalShaderState();
}

class LiquidMetalShaderState extends State<LiquidMetalShader> with SingleTickerProviderStateMixin {
  late final LiquidMetalShaderController _controller;

  @override
  void initState() {
    super.initState();
    _controller = LiquidMetalShaderController.withDefaults(vsync: this);
    _controller.start();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge(_controller.parameters),
      builder: (context, child) {
        return ShaderBuilder(assetKey: 'assets/shaders/liquid_metal.frag', (context, shader, _) {
          return AnimatedSampler((image, size, canvas) {
            shader
              ..setImageSampler(0, image)
              ..setFloatUniforms((uniforms) {
                uniforms
                  ..setSize(size) // size
                  ..setFloat(_controller.time.value) // u_time
                  ..setFloat(1) // u_ratio
                  ..setFloat(1) // u_img_ratio
                  ..setFloat(5) // pattern scale: min 1, max 10
                  ..setFloat(0.04) // dispersion: min 0, max 0.06
                  ..setFloat(1.0) // edge: min 0, max 1
                  ..setFloat(0.05) // pattern blur: min 0, max 0.05
                  ..setFloat(0.9); // liquify: min 0, max 1
              });

            canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), Paint()..shader = shader);
          }, child: child!);
        });
      },
      child: const _Image(),
    );
  }
}

class _Image extends StatefulWidget {
  const _Image();

  @override
  State<_Image> createState() => _ImageState();
}

class _ImageState extends State<_Image> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
    reverseDuration: const Duration(milliseconds: 300),
  );

  late final _opacity = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOut,
    reverseCurve: Curves.easeIn,
  );

  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    _opacity.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.white,
      child: Image.asset(
        'assets/images/ready_or_not_liquid.png',
        opacity: _opacity,
        fit: BoxFit.cover,
      ),
    );
  }
}

class LiquidMetalShaderController {
  LiquidMetalShaderController.withDefaults({required TickerProvider vsync})
    : time = LiquidLiquidMetalShaderEditableParameter(
        minValue: 0,
        maxValue: double.infinity,
        defaultValue: 0.3,
      ) {
    speed = LiquidLiquidMetalShaderEditableParameter(
      minValue: 0,
      maxValue: 1,
      defaultValue: 0.3,
      onValueChanged: _onSpeedChanged,
    );

    _ticker = vsync.createTicker(_onTick);
  }

  final LiquidLiquidMetalShaderEditableParameter time;

  late final LiquidLiquidMetalShaderEditableParameter speed;

  late final Ticker _ticker;

  var _elapsedMilliseconds = 0;

  List<ValueListenable<double>> get parameters => [speed, time];

  void dispose() {
    speed.dispose();
    time.dispose();

    _ticker.dispose();
  }

  void start() {
    _ticker.start();
  }

  void stop() {
    _ticker.stop();
    _elapsedMilliseconds = 0;
  }

  void _onSpeedChanged(double speed) {
    if (speed == 0) {
      stop();
    } else if (!_ticker.isTicking) {
      start();
    }
  }

  void _onTick(Duration elapsed) {
    final milliseconds = elapsed.inMilliseconds;
    final difference = milliseconds - _elapsedMilliseconds;

    time._value.value += difference * speed.value;

    _elapsedMilliseconds = milliseconds;
  }
}

class LiquidLiquidMetalShaderParameter implements ValueListenable<double> {
  LiquidLiquidMetalShaderParameter({
    required this.minValue,
    required this.maxValue,
    required double defaultValue,
  }) : assert(
         defaultValue >= minValue && defaultValue <= maxValue,
         'value is not in the allowed range',
       ),
       _value = ValueNotifier(defaultValue);

  final double minValue;

  final double maxValue;

  final ValueNotifier<double> _value;

  @override
  double get value => _value.value;

  void dispose() {
    _value.dispose();
  }

  @override
  void addListener(VoidCallback listener) {
    _value.addListener(listener);
  }

  @override
  void removeListener(VoidCallback listener) {
    _value.removeListener(listener);
  }
}

class LiquidLiquidMetalShaderEditableParameter extends LiquidLiquidMetalShaderParameter {
  LiquidLiquidMetalShaderEditableParameter({
    required super.minValue,
    required super.maxValue,
    required super.defaultValue,
    ValueChanged<double>? onValueChanged,
  }) : _onValueChanged = onValueChanged;

  final ValueChanged<double>? _onValueChanged;

  set value(double newValue) {
    assert(newValue >= minValue && newValue <= maxValue, 'value is not in the allowed range');

    _value.value = newValue;
    _onValueChanged?.call(newValue);
  }
}
