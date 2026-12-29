// A mirror on a wall. Its image covers the same part of the screen as the glass, mirrored left to right.

// Models paint glints on their mirrors, up to a centimetre before the glass.
bool onGlass() {
    float before = dot(offset.xz, glass[0].xy) - glass[0].z;
    return reflectionPlane.y >= 0.0 && glass[0].w != 0.0 && before > -0.001 && before < 0.01;
}

// Follow the ray to the glass and take the shift of a collected frame back, so the image stays sharp.
// Real silver swallows a little light and more of the red than of the green.
vec4 lookingGlass() {
    vec3 screen = (viewProjection * vec4(offset, 1.0)).xyw;
    vec2 at = (screen.xy / screen.z - jitter - glass[1].xy) / glass[1].zw;
    if (max(abs(at.x), abs(at.y)) > 1.0) return vec4(0.0);
    vec3 image = textureLod(reflectionMap, renderUV(at * vec2(-0.5, 0.5) + 0.5), 0.0).rgb;
    return vec4(vec3(0.90, 0.93, 0.91) * storedLight(image, glass[0].w > 0.0), abs(glass[0].w));
}
