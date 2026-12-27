#version 450

in vec2 inkUV;
in vec4 inkTint;
uniform sampler2D inkAtlas;
out vec4 finalColor;

// Solid shapes sample a white texel. Font atlases supply straight alpha coverage.
void main() {
    finalColor = texture(inkAtlas, inkUV) * inkTint;
}
