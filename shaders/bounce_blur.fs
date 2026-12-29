#version 330

out vec4 finalColor;
uniform sampler2D texture0; // light from nearby surfaces and the distance, a quarter of the size

// Average the sixteen neighbours that searched in different directions. Other surfaces do not count.
void main() {
    ivec2 place = ivec2(gl_FragCoord.xy), last = textureSize(texture0, 0) - 1;
    float depth = texelFetch(texture0, place, 0).a;
    vec4 sum = vec4(0.0);
    for (int y = -2; y < 2; ++y) {
        for (int x = -2; x < 2; ++x) {
            vec4 near = texelFetch(texture0, clamp(place + ivec2(x, y), ivec2(0), last), 0);
            sum += vec4(near.rgb, 1.0) * (max(0.0, 1.0 - abs(near.a - depth) / (0.08 * depth)) + 0.0001);
        }
    }
    finalColor = vec4(sum.rgb / sum.a, depth);
}
