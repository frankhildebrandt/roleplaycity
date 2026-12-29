#version 330

out vec4 finalColor;
uniform sampler2D texture0; // open share of the surroundings, depth and contact shadow, half size

// Average the sixteen neighbours that searched in different directions. Other surfaces do not count.
void main() {
    ivec2 place = ivec2(gl_FragCoord.xy), last = textureSize(texture0, 0) - 1;
    float depth = texelFetch(texture0, place, 0).g;
    vec3 sum = vec3(0.0);
    for (int y = -2; y < 2; ++y) {
        for (int x = -2; x < 2; ++x) {
            vec3 near = texelFetch(texture0, clamp(place + ivec2(x, y), ivec2(0), last), 0).rgb;
            float weight = max(0.0, 1.0 - abs(near.g - depth) / (0.05 * depth)) + 0.0001;
            sum += vec3(near.rb, 1.0) * weight;
        }
    }
    finalColor = vec4(sum.x / sum.z, depth, sum.y / sum.z, 1.0);
}
