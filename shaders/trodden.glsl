// Which way plants give at a place, how much somebody there pushes them and how flat they lie, see trodden.fs.
vec4 treadAt(vec4 view, vec2 place) {
    vec4 here = stampAt(view, place);
    here.xy /= max(length(here.xy), 1.0);
    return vec4(here.xy, min(here.z, 1.0), here.w);
}

// Blades that lie flat hide each other from the light, so a track stays dark in the meadow. Bare ground keeps its colour.
float trackShade(vec2 place, vec3 color) {
    float flattened = smoothstep(0.75, 1.0, stampAt(trodden[0], place).w);
    return 1.0 - 0.26 * flattened * smoothstep(0.01, 0.09, color.g - max(color.r, color.b));
}
