import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_shaders/flutter_shaders.dart';
import 'package:shader_samples/core/extension.dart';

const _rainingDuration = 102; // Matches the heart animation cycle

class RainShader extends StatefulWidget {
  const RainShader({required this.trigger, required this.child, super.key});
  final ValueKey trigger;
  final Widget child;

  @override
  RainShaderState createState() => RainShaderState();
}

class RainShaderState extends State<RainShader> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final _shaderAsset = 'assets/shaders/rain.frag';
  final _repaintBoundaryKey = GlobalKey();
  Size _size = Size.zero;

  ui.FragmentProgram? _fragmentProgram;
  ui.Image? _widgetImage;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: _rainingDuration),
    )..repeat();
    _loadShader();

    WidgetsBinding.instance.addPostFrameCallback((_) => _captureWidget());
  }

  @override
  void didUpdateWidget(covariant RainShader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trigger.value != widget.trigger.value) {
      Future.delayed(const Duration(milliseconds: 200)).then((_) {
        _captureWidget();
      });
    }
  }

  Future<void> _captureWidget() async {
    try {
      final boundary =
          _repaintBoundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;

      if (boundary == null) {
        return;
      }

      if (boundary.debugNeedsPaint) {
        await Future.delayed(const Duration(milliseconds: 20));
        if (boundary.debugNeedsPaint) {
          WidgetsBinding.instance.addPostFrameCallback((_) => _captureWidget());
          return;
        }
      }

      if (!mounted) return;

      final pixelRatio = MediaQuery.of(context).devicePixelRatio.clamp(1.0, 3.0);
      final image = await boundary.toImage(pixelRatio: pixelRatio);
      if (mounted) {
        setState(() {
          _widgetImage?.dispose();
          _widgetImage = image;
        });
      } else {
        image.dispose();
      }
    } catch (e) {
      debugPrint('Error capturing widget: $e');
    }
  }

  Future<void> _loadShader() async {
    _fragmentProgram = await ui.FragmentProgram.fromAsset(_shaderAsset);
    setState(() {});
  }

  @override
  void dispose() {
    _controller.dispose();
    _widgetImage?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final renderShader = _fragmentProgram != null && _widgetImage != null;

    return Stack(
      children: [
        Positioned(
          left: -context.screenSize.width * 1.5,
          child: RepaintBoundary(
            key: _repaintBoundaryKey,
            child: SizedBox(width: _size.width, height: _size.height, child: widget.child),
          ),
        ),

        LayoutBuilder(
          builder: (context, constraints) {
            _size = Size(constraints.maxWidth, constraints.maxHeight);

            if (!renderShader) {
              return const SizedBox.shrink();
            }

            return AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return ShaderBuilder((context, shader, child) {
                  return CustomPaint(
                    size: _size,
                    painter: RainShaderPainter(
                      shader: shader,
                      image: _widgetImage!,
                      time: _controller.value * _rainingDuration,
                      resolution: _size,
                    ),
                  );
                }, assetKey: _shaderAsset);
              },
            );
          },
        ),
      ],
    );
  }
}

class RainShaderPainter extends CustomPainter {
  RainShaderPainter({
    required this.shader,
    required this.image,
    required this.time,
    required this.resolution,
  });
  final ui.FragmentShader shader;
  final ui.Image image;
  final double time;
  final Size resolution;

  @override
  void paint(Canvas canvas, Size size) {
    shader
      ..setFloat(0, size.width) // iResolution.x
      ..setFloat(1, size.height) // iResolution.y
      ..setFloat(2, time) // iTime
      ..setImageSampler(0, image); // iChannel0

    final paint = Paint()..shader = shader;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
  }

  @override
  bool shouldRepaint(covariant RainShaderPainter oldDelegate) => true;
}

// // Heartfelt - by Martijn Steinrucken aka BigWings - 2017
// // License Creative Commons Attribution-NonCommercial-ShareAlike 3.0 Unported License.
// // Ported from Shadertoy to Flutter fragment shader format.

// #include <flutter/runtime_effect.glsl>

// uniform vec2 iResolution;
// uniform vec2 iMouse;
// uniform float iTime;
// uniform sampler2D iChannel0;

// out vec4 fragColor;

// #define S(a, b, t) smoothstep(a, b, t)
// #define HAS_HEART
// #define USE_POST_PROCESSING

// vec3 N13(float p) {
//     vec3 p3 = fract(vec3(p) * vec3(.1031,.11369,.13787));
//     p3 += dot(p3, p3.yzx + 19.19);
//     return fract(vec3((p3.x + p3.y)*p3.z, (p3.x+p3.z)*p3.y, (p3.y+p3.z)*p3.x));
// }

// vec4 N14(float t) {
//     return fract(sin(t*vec4(123., 1024., 1456., 264.))*vec4(6547., 345., 8799., 1564.));
// }

// float N(float t) {
//     return fract(sin(t*12345.564)*7658.76);
// }

// float Saw(float b, float t) {
//     return S(0., b, t)*S(1., b, t);
// }

// vec2 DropLayer2(vec2 uv, float t) {
//     vec2 UV = uv;

//     uv.y += t*0.75;
//     vec2 a = vec2(6., 1.);
//     vec2 grid = a*2.;
//     vec2 id = floor(uv*grid);

//     float colShift = N(id.x);
//     uv.y += colShift;

//     id = floor(uv*grid);
//     vec3 n = N13(id.x*35.2+id.y*2376.1);
//     vec2 st = fract(uv*grid)-vec2(.5, 0);

//     float x = n.x-.5;

//     float y = UV.y*20.;
//     float wiggle = sin(y+sin(y));
//     x += wiggle*(.5-abs(x))*(n.z-.5);
//     x *= .7;
//     float ti = fract(t+n.z);
//     y = (Saw(.85, ti)-.5)*.9+.5;
//     vec2 p = vec2(x, y);

//     float d = length((st-p)*a.yx);

//     float mainDrop = S(.4, .0, d);

//     float r = sqrt(S(1., y, st.y));
//     float cd = abs(st.x-x);
//     float trail = S(.23*r, .15*r*r, cd);
//     float trailFront = S(-.02, .02, st.y-y);
//     trail *= trailFront*r*r;

//     y = UV.y;
//     float trail2 = S(.2*r, .0, cd);
//     float droplets = max(0., (sin(y*(1.-y)*120.)-st.y))*trail2*trailFront*n.z;
//     y = fract(y*10.)+(st.y-.5);
//     float dd = length(st-vec2(x, y));
//     droplets = S(.3, 0., dd);
//     float m = mainDrop+droplets*r*trailFront;

//     return vec2(m, trail);
// }

// float StaticDrops(vec2 uv, float t) {
//     uv *= 40.;

//     vec2 id = floor(uv);
//     uv = fract(uv)-.5;
//     vec3 n = N13(id.x*107.45+id.y*3543.654);
//     vec2 p = (n.xy-.5)*.7;
//     float d = length(uv-p);

//     float fade = Saw(.025, fract(t+n.z));
//     float c = S(.3, 0., d)*fract(n.z*10.)*fade;
//     return c;
// }

// vec2 Drops(vec2 uv, float t, float l0, float l1, float l2) {
//     float s = StaticDrops(uv, t)*l0;
//     vec2 m1 = DropLayer2(uv, t)*l1;
//     vec2 m2 = DropLayer2(uv*1.85, t)*l2;

//     float c = s+m1.x+m2.x;
//     c = S(.3, 1., c);

//     return vec2(c, max(m1.y*l0, m2.y*l1));
// }

// // Simple blur sampling (替代 textureLod)
// vec3 blurSample(vec2 uv, float blur) {
//     vec3 col = vec3(0.0);
//     float total = 0.0;
//     float blurSize = blur * 0.01;

//     for (float x = -2.0; x <= 2.0; x += 1.0) {
//         for (float y = -2.0; y <= 2.0; y += 1.0) {
//             vec2 offset = vec2(x, y) * blurSize;
//             col += texture(iChannel0, uv + offset).rgb;
//             total += 1.0;
//         }
//     }
//     return col / total;
// }

// void main() {
//     vec2 fragCoord = FlutterFragCoord().xy;
//     vec2 uv = (fragCoord.xy-.5*iResolution.xy) / iResolution.y;
//     vec2 UV = fragCoord.xy/iResolution.xy;
//     vec3 M = vec3(iMouse.xy/iResolution.xy, 0.0);
//     float T = iTime+M.x*2.;

//     #ifdef HAS_HEART
//     T = mod(iTime, 102.);
//     T = mix(T, M.x*102., M.z>0.?1.:0.);
//     #endif

//     float t = T*.2;

//     float rainAmount = sin(T*.05)*.3+.7;

//     float maxBlur = mix(3., 6., rainAmount);
//     float minBlur = 2.;

//     float story = 0.;
//     float heart = 0.;

//     #ifdef HAS_HEART
//     story = S(0., 70., T);

//     t = min(1., T/70.);
//     t = 1.-t;
//     t = (1.-t*t)*70.;

//     float zoom= mix(.3, 1.2, story);
//     uv *=zoom;
//     minBlur = 4.+S(.5, 1., story)*3.;
//     maxBlur = 6.+S(.5, 1., story)*1.5;

//     vec2 hv = uv-vec2(.0, -.1);
//     hv.x *= .5;
//     float s = S(110., 70., T);
//     hv.y-=sqrt(abs(hv.x))*.5*s;
//     heart = length(hv);
//     heart = S(.4*s, .2*s, heart)*s;
//     rainAmount = heart;

//     maxBlur-=heart;
//     uv *= 1.5;
//     t *= .25;
//     #else
//     float zoom = -cos(T*.2);
//     uv *= .7+zoom*.3;
//     #endif
//     UV = (UV-.5)*(.9+zoom*.1)+.5;

//     float staticDrops = S(-.5, 1., rainAmount)*2.;
//     float layer1 = S(.25, .75, rainAmount);
//     float layer2 = S(.0, .5, rainAmount);

//     vec2 c = Drops(uv, t, staticDrops, layer1, layer2);

//     vec2 e = vec2(.001, 0.);
//     float cx = Drops(uv+e, t, staticDrops, layer1, layer2).x;
//     float cy = Drops(uv+e.yx, t, staticDrops, layer1, layer2).x;
//     vec2 n = vec2(cx-c.x, cy-c.x);

//     #ifdef HAS_HEART
//     n *= 1.-S(60., 85., T);
//     c.y *= 1.-S(80., 100., T)*.8;
//     #endif

//     float focus = mix(maxBlur-c.y, minBlur, S(.1, .2, c.x));
//     vec3 col = blurSample(UV+n, focus);

//     #ifdef USE_POST_PROCESSING
//     t = (T+3.)*.5;
//     float colFade = sin(t*.2)*.5+.5+story;
//     col *= mix(vec3(1.), vec3(.8, .9, 1.3), colFade);
//     float fade = S(0., 10., T);
//     float lightning = sin(t*sin(t*10.));
//     lightning *= pow(max(0., sin(t+sin(t))), 10.);
//     col *= 1.+lightning*fade*mix(1., .1, story*story);
//     col *= 1.-dot(UV-=.5, UV);

//     #ifdef HAS_HEART
//         col = mix(pow(col, vec3(1.2)), col, heart);
//         fade *= S(102., 97., T);
//     #endif

//     col *= fade;
//     #endif

//     fragColor = vec4(col, 1.);
// }
