// Sourced from https://www.shadertoy.com/view/4dXBW2

#include <flutter/runtime_effect.glsl>

uniform vec2 iResolution;
uniform vec2 iMouse;
uniform float iTime;
uniform sampler2D iChannel0;

out vec4 fragColor;

float sat(float t) {
    return clamp(t, 0.0, 1.0);
}

vec2 sat2(vec2 t) {
    return clamp(t, 0.0, 1.0);
}

// Remaps interval [a;b] to [0;1]
float remap(float t, float a, float b) {
    return sat((t - a) / (b - a));
}

// Note: /\ t=[0;0.5;1], y=[0;1;0]
float linterp(float t) {
    return sat(1.0 - abs(2.0 * t - 1.0));
}

vec3 spectrum_offset(float t) {
    vec3 ret;
    float lo = step(t, 0.5);
    float hi = 1.0 - lo;
    float w = linterp(remap(t, 1.0 / 6.0, 5.0 / 6.0));
    float neg_w = 1.0 - w;
    ret = vec3(lo, 1.0, hi) * vec3(neg_w, w, neg_w);
    return pow(ret, vec3(1.0 / 2.2));
}

// Note: [0;1]
float rand(vec2 n) {
    return fract(sin(dot(n.xy, vec2(12.9898, 78.233))) * 43758.5453);
}

// Note: [-1;1]
float srand(vec2 n) {
    return rand(n) * 2.0 - 1.0;
}

float mytrunc(float x, float num_levels) {
    return floor(x * num_levels) / num_levels;
}

vec2 mytrunc2(vec2 x, float num_levels) {
    return floor(x * num_levels) / num_levels;
}

void main() {
    vec2 fragCoord = FlutterFragCoord().xy;
    vec2 uv = fragCoord.xy / iResolution.xy;

    float time = mod(iTime * 100.0, 32.0) / 110.0;

    // Glitch intensity based on mouse X position (0.1 to 1.0)
    float GLITCH = 0.1 + iMouse.x / iResolution.x;

    float gnm = sat(GLITCH);
    float rnd0 = rand(mytrunc2(vec2(time, time), 6.0));
    float r0 = sat((1.0 - gnm) * 0.7 + rnd0);
    float rnd1 = rand(vec2(mytrunc(uv.x, 10.0 * r0), time));
    float r1 = 0.5 - 0.5 * gnm + rnd1;
    r1 = 1.0 - max(0.0, ((r1 < 1.0) ? r1 : 0.9999999));
    float rnd2 = rand(vec2(mytrunc(uv.y, 40.0 * r1), time));
    float r2 = sat(rnd2);

    float rnd3 = rand(vec2(mytrunc(uv.y, 10.0 * r0), time));
    float r3 = (1.0 - sat(rnd3 + 0.8)) - 0.1;

    float pxrnd = rand(uv + time);

    float ofs = 0.05 * r2 * GLITCH * (rnd0 > 0.5 ? 1.0 : -1.0);
    ofs += 0.5 * pxrnd * ofs;

    uv.y += 0.1 * r3 * GLITCH;

    const int NUM_SAMPLES = 20;
    const float RCP_NUM_SAMPLES_F = 1.0 / float(NUM_SAMPLES);

    vec4 sum = vec4(0.0);
    vec3 wsum = vec3(0.0);
    for (int i = 0; i < NUM_SAMPLES; ++i) {
        float t = float(i) * RCP_NUM_SAMPLES_F;
        uv.x = sat(uv.x + ofs * t);
        vec4 samplecol = texture(iChannel0, uv);
        vec3 s = spectrum_offset(t);
        samplecol.rgb = samplecol.rgb * s;
        sum += samplecol;
        wsum += s;
    }
    sum.rgb /= wsum;
    sum.a *= RCP_NUM_SAMPLES_F;

    fragColor.a = sum.a;
    fragColor.rgb = sum.rgb;
}
