// Sourced from https://gist.github.com/dkun7944/2f793643e469029fb4e7d700f0645ffc

#include <flutter/runtime_effect.glsl>

uniform vec2 iResolution;
uniform float iTime;
uniform sampler2D iChannel0;

out vec4 fragColor;

void main() {
    vec2 position = FlutterFragCoord().xy;

    float t = iTime;
    vec2 viewSize = iResolution;

    float uv_y_dynamic_island_offset = 0.46;

    float t2 = pow(t, 2.0);
    float t3 = pow(t, 3.0);

    // Normalized pixel coordinates (from 0 to 1)
    vec2 uv = position / viewSize;
    // Flipped Y for effect calculations (effect goes bottom to top)
    vec2 effect_uv = vec2(uv.x, 1.0 - uv.y);

    vec2 uv_stretch = vec2(
        uv.x + ((uv.x - 0.5) * pow(effect_uv.y, 6.0) * t3 * 0.1),
        uv.y + (uv.y - 0.5) * pow(effect_uv.y, 6.0) * t2 * 0.02
    );
    uv_stretch = mix(uv, uv_stretch, smoothstep(1.1, 1.0, t));
    vec4 color = texture(iChannel0, uv_stretch);

    vec2 bang_offset = vec2(0.0);
    float bang_d = 0.0;
    if (t >= 1.0) {
        float aT = t - 1.0;
        vec2 uv2 = effect_uv;
        uv2 -= 0.5;
        uv2.x *= viewSize.x / viewSize.y;

        vec2 uv_bang = vec2(uv2.x, uv2.y);
        vec2 uv_bang_origin = vec2(uv_bang.x, uv_bang.y - uv_y_dynamic_island_offset);
        bang_d = (aT * 0.16) / length(uv_bang_origin);
        bang_d = smoothstep(0.09, 0.05, bang_d) * smoothstep(0.04, 0.07, bang_d) * (effect_uv.y + 0.05);
        bang_offset = vec2(-8.0 * bang_d * uv2.x, 4.0 * bang_d * (uv2.y - 0.4)) * 0.1;

        float bang_d2 = ((aT - 0.085) * 0.14) / length(uv_bang_origin);
        bang_d2 = smoothstep(0.09, 0.05, bang_d2) * smoothstep(0.04, 0.07, bang_d2) * (effect_uv.y + 0.05);
        bang_offset += vec2(-8.0 * bang_d2 * uv2.x, 4.0 * bang_d2 * (uv2.y - 0.4)) * -0.02;
    }

    vec2 uv_stretch_bang = uv_stretch + bang_offset;
    color = texture(iChannel0, uv_stretch_bang);
    color += bang_d * 500.0 * smoothstep(1.05, 1.1, t);

    float Pi = 6.28318530718 * 2.0;
    float Directions = 60.0;
    float Quality = 10.0;
    float Radius = t2 * 0.1 * pow(effect_uv.y, 6.0) * 0.5;
    Radius *= smoothstep(1.3, 0.9, t);
    Radius += bang_d * 0.05;

    // Blur calculations
    for (float d = 0.0; d < Pi; d += Pi / Directions) {
        for (float i = 1.0 / Quality; i <= 1.0; i += 1.0 / Quality) {
            vec2 blurPos = uv_stretch_bang + vec2(cos(d), sin(d)) * Radius * i;
            color += texture(iChannel0, blurPos);
        }
    }
    color /= Quality * Directions;

    vec2 light_uv = effect_uv;
    light_uv -= 0.5;
    light_uv.x *= viewSize.x / viewSize.y;

    vec2 lighten_uv = vec2(light_uv.x * 0.65, light_uv.y - t + 0.5);
    float d = smoothstep(0.0, 0.6, 0.1 / length(lighten_uv) - uv_y_dynamic_island_offset) * 0.25;
    float t_smooth = smoothstep(0.0, 0.3, t);
    d *= t_smooth;
    color = color + vec4(color.r * d, color.g * d, 0.0, 1.0); // yellow blob

    vec2 lighten2_uv = vec2(light_uv.x * 0.4, light_uv.y - uv_y_dynamic_island_offset);
    float d2 = smoothstep(0.0, 0.5, pow(1.0 - length(lighten2_uv), 28.0)) * 0.5;
    float t2_smooth = smoothstep(0.0, 1.0, t2) * 1.0;
    d2 *= t2_smooth;
    d2 *= smoothstep(1.13, 1.0, t);
    color = vec4(color.rgb * (1.0 - d2), 1.0) + vec4(vec3(d2), 1.0); // white blob

    fragColor = color;
}
