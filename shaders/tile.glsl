// Project from a nearby, camera-independent anchor. Whole tiles along each axis
// can be dropped before the dot product because the cell coordinates are integers.
float tiled(vec3 axis, vec3 start, vec3 delta) {
    const float span = 128.0;
    vec3 grid = start / span;
    vec3 local = delta + fract(grid) * span;
    return dot(local, axis) + fract(dot(floor(grid), fract(axis * span)));
}
