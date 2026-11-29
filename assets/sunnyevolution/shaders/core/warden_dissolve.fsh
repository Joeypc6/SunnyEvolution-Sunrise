#version 330
#extension GL_ARB_separate_shader_objects : require

// Sunny Evolution: the Eclipse Warden's body while it dies (14-visuals "Death animation"): the warden texture with a
// dissolve mask growing from 0 to the whole body over the 200 death ticks, so the body crumbles away. Opaque.
//
// Per vertex: texCoord0 = the dragon model's texture coordinates (0..1 of `fx/chaos_guardian`). vertexColor.rgb = the
// world light multiplier; vertexColor.a = the death progress q = death ticks / 200.
// Our own mask (no copied dissolve texture): blocky value noise at 64 cells across the texture plus a finer grain.

#include <sunrise:pipeline_sprite.glsl>

layout(location = 0) in vec2 texCoord0;
layout(location = 1) in vec4 vertexColor;

layout(location = 0) out vec4 fragColor;

float hash12(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}

float vnoise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash12(i), hash12(i + vec2(1.0, 0.0)), u.x), mix(hash12(i + vec2(0.0, 1.0)), hash12(i + vec2(1.0, 1.0)), u.x), u.y);
}

void main() {
    vec4 tex = sampleSprite(texCoord0);
    if (tex.a < 0.1) {
        discard;
    }
    float q = vertexColor.a;
    float mask = 0.7 * vnoise(texCoord0 * 64.0) + 0.3 * hash12(floor(texCoord0 * 256.0));
    if (mask < q) {
        discard;
    }
    // The edge of the crumbling glows a little.
    float edge = smoothstep(q + 0.06, q, mask) * step(0.001, q);
    vec3 colour = tex.rgb * vertexColor.rgb + edge * vec3(0.6, 0.05, 0.02);
    fragColor = vec4(colour, 1.0);
}
