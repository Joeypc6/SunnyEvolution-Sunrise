#version 330
#extension GL_ARB_separate_shader_objects : require

// Sunny Evolution: the energy vault's default ("fancy") shell (14-visuals "Shell, default look").
//
// Drawn per geodesic triangle. Each triangle maps onto the texture-space triangle (0,0) (0,1) (1,1); the CPU adds
// 4 x the face index to u so every face has its own random pattern (texCoord0.x = 4 * face + u).
// The mesh is drawn three times with the same corners; the vertex alpha picks which band this pass draws
// (0x40 frame, 0x80 inner band, 0xC0 interior contour lines) and the vertex rgb is that band's colour.
// Opaque pipeline: drawn pixels are fully opaque, every other pixel is discarded so the core shows through.
// Detail (our addition to the spec look): the legacy shell's overlay texture (white, its alpha the pattern) is
// sampled across each face and brightens or darkens the bands a little (x 0.8 .. 1.15).

#include <minecraft:globals.glsl>
#include <sunrise:pipeline_sprite.glsl>

layout(location = 0) in vec2 texCoord0;
layout(location = 1) in vec4 vertexColor;

layout(location = 0) out vec4 fragColor;

const float TAU = 6.2831853;
// The incircle of the right triangle with unit legs.
const float INRADIUS = 0.29289322;
const vec2 INCENTRE = vec2(0.29289322, 0.70710678);

float hash12(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}

// Smooth value noise in -1..1, periodic in x with an integer period (the angle wraps without a seam).
float pnoise(vec2 p, float period) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    float x0 = mod(i.x, period);
    float x1 = mod(i.x + 1.0, period);
    float a = hash12(vec2(x0, i.y));
    float b = hash12(vec2(x1, i.y));
    float c = hash12(vec2(x0, i.y + 1.0));
    float d = hash12(vec2(x1, i.y + 1.0));
    return mix(mix(a, b, u.x), mix(c, d, u.x), u.y) * 2.0 - 1.0;
}

void main() {
    float face = floor(texCoord0.x * 0.25);
    vec2 uv = vec2(texCoord0.x - face * 4.0, texCoord0.y);

    // Edge distance: 0 on the border, 1 at the face's middle.
    float edge = min(min(uv.x, 1.0 - uv.y), (uv.y - uv.x) * 0.70710678);
    float e = clamp(edge / INRADIUS, 0.0, 1.0);

    // Polar coordinates around the face centre: angle in turns, distance in inradii.
    vec2 d = uv - INCENTRE;
    float ang = fract(atan(d.y, d.x) / TAU + 1.0);
    float r = length(d) / INRADIUS;

    vec3 colour;
    if (vertexColor.a < 0.375) {
        // Frame band: e 0..0.094 and 0.281..0.3125; 48 static segments, each -0.1..+0.1 brighter.
        if (!(e < 0.094 || (e > 0.281 && e < 0.3125))) {
            discard;
        }
        float seg = floor(ang * 48.0);
        colour = vertexColor.rgb + (hash12(vec2(seg, face)) * 0.2 - 0.1);
    } else if (vertexColor.a < 0.625) {
        // Inner band: e 0.094..0.281; 48 segments darkened 0..0.3, sliding one turn per 100 s (2000 ticks).
        if (e < 0.094 || e > 0.281) {
            discard;
        }
        // GameTime is (game time mod 24000) / 24000, so x 12 is one turn per 2000 ticks without a seam.
        float slide = fract(GameTime * 12.0);
        float seg = floor(fract(ang - slide) * 48.0);
        colour = vertexColor.rgb * (1.0 - 0.3 * hash12(vec2(seg + 101.0, face)));
    } else {
        // Interior: flowing contour lines of a polar noise field, 3 octaves at base frequency 32.
        if (e <= 0.3125) {
            discard;
        }
        // 0.05 noise units per second = GameTime x 24000 / 20 x 0.05.
        float flow = GameTime * 60.0;
        float n = 0.0;
        for (int i = 1; i <= 3; i++) {
            float k = exp2(float(i));
            float f = 32.0 * k;
            n += (1.5 / k) * pnoise(vec2(ang * f, r * 0.4 * f - flow + face * 13.0), f);
        }
        // Weight 0 next to the frame, full at the centre; a strong falloff keeps the centre empty.
        float w = clamp((e - 0.3125) / 0.6875, 0.0, 1.0);
        float field = 1.1 + n * w - 2.0 * pow(e, 6.0);
        if (field < 0.75 || field > 1.0) {
            discard;
        }
        colour = vertexColor.rgb;
    }
    float detail = sampleSprite(uv).a;
    colour *= mix(0.8, 1.15, detail);
    fragColor = vec4(clamp(colour, 0.0, 1.0), 1.0);
}
