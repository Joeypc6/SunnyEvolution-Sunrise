#version 330
#extension GL_ARB_separate_shader_objects : require

// Sunny Evolution: the stellar reactor's final explosion (14-visuals "Final explosion (visual)").
// KIND (a pipeline define): 0 the fireball and the blast domes (fire palette), 1 the leading shock rings (blue to
// white), 2 the ground haze (plain vertex colour).
//
// Per vertex: texCoord0.x = longitude (0..1) + 2 x round(100 x drift), the noise's drift in noise units (0.005 per
// tick plus the part's random offset); texCoord0.y = latitude 0..1. vertexColor.r = K / 5, where the brightness
// b = 5 y K + noise (y = |latitude - 0.5|; K = 0.5 + g for the fireball, 4 - 3a for a ring, 4 - a for a dome);
// vertexColor.g = the part's alpha factor A. Noise: 7 octaves at base frequency 16 over (longitude x 6, y x 0.5).
// Alpha = max(0, 2 - b) x A.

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

// Smooth value noise in -1..1, periodic in x with period `px` (the longitude wraps without a seam).
float vnoise(vec3 p, float px) {
    vec3 i = floor(p);
    vec3 f = fract(p);
    vec3 u = f * f * (3.0 - 2.0 * f);
    float x0 = mod(i.x, px);
    float x1 = mod(i.x + 1.0, px);
    float r = 0.0;
    for (int c = 0; c < 8; c++) {
        vec3 o = vec3(float(c & 1), float((c >> 1) & 1), float((c >> 2) & 1));
        vec3 q = vec3(o.x > 0.5 ? x1 : x0, i.y + o.y, i.z + o.z);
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
#if KIND == 2
    fragColor = vertexColor;
#else
    float k = floor(texCoord0.x * 0.5);
    float lon = texCoord0.x - 2.0 * k;
    float drift = k / 100.0;
    float y = abs(clamp(texCoord0.y, 0.0, 1.0) - 0.5);
    float K = vertexColor.r * 5.0;
    float A = vertexColor.g;
    float n = 0.0;
    for (int o = 1; o <= 7; o++) {
        float m = exp2(float(o));
        float f = 16.0 * m;
        n += (1.5 / m) * max(vnoise(vec3(fract(lon) * 6.0 * f, y * 0.5 * f, drift * m), 6.0 * f), -1.0);
    }
    float b = 5.0 * y * K + n;
    float alpha = clamp(max(0.0, 2.0 - b) * A, 0.0, 1.0);
#if KIND == 1
    float bb = max(b, 0.8);
    vec3 colour = clamp(vec3(0.0, 0.5 * bb * bb, bb * bb * bb), 0.0, 1.0);
#else
    vec3 colour = fire(b);
#endif
    if (alpha <= 0.003) {
        discard;
    }
    fragColor = vec4(colour, alpha);
#endif
}
