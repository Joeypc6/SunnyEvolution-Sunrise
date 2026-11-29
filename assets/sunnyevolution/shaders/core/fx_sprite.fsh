#version 330
#extension GL_ARB_separate_shader_objects : require

// Sunny Evolution: one sprite of the block atlas tinted by the vertex colour, full-bright.
// Used by the vault core, the legacy shell, the stabilizer spheres and beams, and the pylon sphere and pulse.
// The vertex stage is minecraft:core/position_tex_color (texCoord0 at location 0, vertexColor at location 1).
// OPAQUE (defined on the opaque pipelines): every pixel drawn at full alpha.
// Otherwise: zero-alpha texels are discarded, the rest blend by the pipeline's blend mode.

#include <sunrise:pipeline_sprite.glsl>

layout(location = 0) in vec2 texCoord0;
layout(location = 1) in vec4 vertexColor;

layout(location = 0) out vec4 fragColor;

void main() {
    vec4 color = sampleSprite(texCoord0) * vertexColor;
#ifdef OPAQUE
    fragColor = vec4(color.rgb, 1.0);
#else
    if (color.a <= 0.0) {
        discard;
    }
    fragColor = color;
#endif
}
