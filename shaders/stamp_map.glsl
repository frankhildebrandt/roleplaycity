// What presses on the ground around the camera, a layer for each kind of stamp. See native/gpu/stamp_maps.hpp.
uniform sampler2DArray stampMap;

// Look a layer up that fades out towards the border of the map.
vec4 stampAt(vec4 view, vec2 place) {
    if (view.w == 0.0) return vec4(0.0);
    vec2 at = (place - view.xy) / view.z, border = abs(at - 0.5);
    return textureLod(stampMap, vec3(at, view.w - 1.0), 0.0) * (1.0 - smoothstep(0.44, 0.49, max(border.x, border.y)));
}
