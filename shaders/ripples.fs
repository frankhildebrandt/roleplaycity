#version 330

in vec2 spot;
flat in vec4 ring;
out vec4 finalColor;        // slope of the water, nothing, cover of the foam

// A short train of waves on the circle. The foam stays behind in its middle and spreads slowly.
void main() {
    float away = length(spot), crest = (away - ring.x) / ring.y;
    float train = sin(6.2832 * crest) * exp(-2.2 * crest * crest) * (1.0 - smoothstep(1.2, 1.6, abs(crest)));
    float churned = 1.0 - smoothstep(0.25, 1.0, away / (0.25 + 0.55 * ring.x));
    finalColor = vec4(ring.z * train * spot / max(away, 0.02), 0.0, ring.w * churned);
}
