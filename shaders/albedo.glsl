// Records the colour of a surface without its light, so the light of its neighbours can fall on it later.
#ifdef RPC_GPU
out vec4 finalAlbedo; // square root of the reflected share, then the cover, see brittle.glsl

void recordAlbedo(vec3 reflected, float cover) {
    finalAlbedo = vec4(sqrt(clamp(reflected, 0.0, 1.0)), cover);
}
#else
void recordAlbedo(vec3 reflected, float cover) {}
#endif

// Take the glow of a surface out of its colour, given the light with and without the glow.
vec3 withoutGlow(vec3 reflected, vec3 lit, vec3 glowing) {
    return reflected * min(1.0, luma(lit) / max(luma(glowing), 0.0001));
}
