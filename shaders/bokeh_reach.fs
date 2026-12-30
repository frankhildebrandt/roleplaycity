#version 330

out vec4 finalColor;
uniform sampler2D layer;    // from bokeh_split.fs

// The most blurred foreground in a tile of 16 pixels, so the next pass knows how far it has to search.
void main() {
    ivec2 corner = 16 * ivec2(gl_FragCoord.xy), last = textureSize(layer, 0) - 1;
    float blur = 0.0;
    for (int i = 0; i < 256; ++i)
        blur = max(blur, -texelFetch(layer, min(corner + ivec2(i % 16, i / 16), last), 0).a);
    finalColor = vec4(blur);
}
