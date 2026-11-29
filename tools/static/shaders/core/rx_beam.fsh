#version 330
#extension GL_ARB_separate_shader_objects : require

// Sunny Evolution: the stellar reactor's beams (14-visuals "Beams between components and the core"). Translucent.
// KIND (a pipeline define): 0 the field injector beam (red), 1 the stabilizer field beam (blue sheath),
// 2 the stabilizer extraction beam (orange, inside the sheath).
//
// Per vertex: texCoord0 = (around the beam 0..1, along: 1 at the main segment's start falling to 0 at its end; the
// emitter segment runs 0.1 -> 0). vertexColor.r = the beam's power P; vertexColor.g and .b = the game clock in ticks,
// 16 bits over 0..2500 (every scroll below is a whole number of noise periods after 2500 ticks, so the wrap does not
// show); vertexColor.a = 1 on the main segment, 0.5 on the emitter segment.
// v = 0.8 - 1.5 (1 - P) + 7 octaves of noise (base frequency 8, or 6 for extraction), then v x 4 (1.25 - P);
// emitters fade by 15 x along toward their start, main segments by 1.5 (1 - along)^2 toward the core.

#ifndef KIND
#define KIND 0
#endif

layout(location = 0) in vec2 texCoord0;
layout(location = 1) in vec4 vertexColor;

layout(location = 0) out vec4 fragColor;

float hash13(vec3 p3) {
    p3 = fract(p3 * 0.1031);
    p3 += dot(p3, p3.zyx + 31.32);
    return fract((p3.x + p3.y) * p3.z);
}

// Smooth value noise in -1..1, periodic per axis with the whole-cell periods `per`.
float vnoise(vec3 p, vec3 per) {
    vec3 i = floor(p);
    vec3 f = fract(p);
    vec3 u = f * f * (3.0 - 2.0 * f);
    float r = 0.0;
    for (int c = 0; c < 8; c++) {
        vec3 o = vec3(float(c & 1), float((c >> 1) & 1), float((c >> 2) & 1));
        vec3 q = mod(i + o, per);
        vec3 wt = mix(1.0 - u, u, o);
        r += hash13(q) * wt.x * wt.y * wt.z;
    }
    return r * 2.0 - 1.0;
}

vec3 fire(float x) {
    x = clamp(x, 0.0, 2.0);
    return clamp(vec3(1.6 * x, 1.1 * x * x, 0.55 * x * x * x), 0.0, 1.0);
}

void main() {
    float P = vertexColor.r;
    float t = (floor(vertexColor.g * 255.0 + 0.5) * 256.0 + floor(vertexColor.b * 255.0 + 0.5)) / 65536.0 * 2500.0;
    bool emitter = vertexColor.a < 0.75;
    float around = texCoord0.x;
    float along = texCoord0.y;

#if KIND == 2
    float freq = 6.0;
    // Away from the core at 0.02 per tick, around at -0.01 per tick.
    vec2 st = vec2(around - 0.01 * t, along - 0.02 * t);
#elif KIND == 1
    float freq = 8.0;
    // Around at 0.01 per tick, toward the core at 0.04 per tick.
    vec2 st = vec2(around + 0.01 * t, along + 0.04 * t);
#else
    float freq = 8.0;
    vec2 st = vec2(around, along + 0.04 * t);
#endif
    // The beam clock B = t x 0.02 drifts the noise in its third dimension.
    float clock = 0.02 * t;
    float n = 0.0;
    for (int k = 1; k <= 7; k++) {
        float m = exp2(float(k));
        float f = freq * m;
        vec3 per = vec3(f, f * 100.0, 50.0 * m);
        n += (1.5 / m) * max(vnoise(vec3(fract(st.x) * f, fract(st.y / 100.0) * f * 100.0, fract(clock / 50.0) * 50.0 * m), per), -1.0);
    }
    float v = 0.8 - 1.5 * (1.0 - P) + n;
    v = v * 4.0 * (1.25 - P);
    if (emitter) {
        v -= 15.0 * along;
    } else {
        v -= 1.5 * (1.0 - along) * (1.0 - along);
    }

    vec4 colour;
#if KIND == 2
    float e = v * P;
    colour = vec4(fire(e), clamp(e, 0.0, 1.0));
#elif KIND == 1
    float co = abs(1.0 - 2.0 * v);
    colour = vec4(vec3(0.4 * v * co, 2.0 * co * co, 4.0 * co * co * co) * P, max(1.5 * (v - 0.25), 0.2 * along * P));
#else
    float co = abs(1.0 - 2.0 * v);
    colour = vec4(4.0 * co, 0.3 * v * co * co, 0.1 * v * co * co * co, max(1.5 * (v - 0.25), 0.2 * along)) * P;
#endif
    colour = clamp(colour, 0.0, 1.0);
    if (colour.a <= 0.003) {
        discard;
    }
    fragColor = colour;
}
