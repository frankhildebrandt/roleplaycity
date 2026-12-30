// How many metres of leaves the sun crosses on its way to this place, blurred over a few leaves. Shadows end in the
// distance, so there the round shape of the crown has to tell.
float leavesAbove(float thick) {
    for (int i = 0; i < 3; ++i) {
        vec4 at = inLayer(i, vec3(0.0));
        if (at.w < 0.5) continue;
        float light = 0.0;
        for (int j = 0; j < 4; ++j) {
            vec2 near = 0.12 * looks[2 * j + 1] / cascade[i].x * cascade[i].y;
            float depth = textureLod(shadowDepth, vec3(renderUV(at.xy + near), float(i)), 0.0).r;
            light += 0.25 * exp(-max((at.z - depth) * cascade[i].z, 0.0));
        }
        return -log(max(light, 0.0001));
    }
    return thick;
}

// Sunlight that passes through a crown toward the eye. Thin places at its edge glow, the inside stays dark.
vec3 backlight(vec3 v, float thick) {
    float toward = dot(-v, sun);
    if (toward <= 0.0) return vec3(0.0);
    float path = 2.5 * thick * thick;
    path = max(leavesAbove(path), path);
    return vec3(1.05, 1.15, 0.50) * pow(toward, 5.0) * exp(-1.1 * path) * cloudLight();
}
