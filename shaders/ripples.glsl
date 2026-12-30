// The slope of the rings around everything that moves in the water and the foam it leaves, see ripples.fs. A pixel in
// metres hides what is too fine for it, and the waves of a storm swallow the rings. Where many of them meet, the water
// gets no steeper than waves can be.
vec4 rippleAt(vec2 place, float pixel) {
#if defined(RPC_GPU) && !defined(RPC_PICTURES)
    float wind = seaState(weather).y;
    vec4 water = stampAt(wakes, place) * (1.0 - smoothstep(0.08, 0.35, pixel));
    water.xy /= 1.0 + 1.6 * length(water.xy);
    return vec4(water.xy * (1.0 - 0.9 * smoothstep(0.35, 0.95, wind)), 0.0, water.a);
#else
    return vec4(0.0);
#endif
}

// Each wave of a ring gathers sunlight on one side and spreads it on the other. That shows down to the bed.
float gathered(vec2 slope, float visible) {
    return clamp(1.0 - 3.4 * visible * dot(slope, sun.xz), 0.55, 1.7);
}
