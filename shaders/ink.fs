#version 330

#include "tone.glsl"
in vec2 inkUV;
in vec4 inkTint;
uniform sampler2D inkAtlas;
uniform float linearTarget;
uniform float shine;    // above one for the letters of a lit sign
out vec4 finalColor;

// Solid shapes sample a white texel. Font atlases supply straight alpha coverage.
// Letters contrast with their board, which decides how far their soft edges reach once they are light.
void main() {
    finalColor = texture(inkAtlas, inkUV) * inkTint;
    if (linearTarget > 0.0) {
        float board = 1.0 - luma(finalColor.rgb);
        finalColor = vec4(shine * undisplay(finalColor.rgb), lightCover(finalColor.rgb, finalColor.a, board));
    }
}
