uniform mat4 model;             // to positions relative to origin
uniform int surface;            // 0 painted geometry, 12 textured objects, 13 rain
uniform vec4 placement[128];    // position and scale, then rotation (x, y, z, w)

vec3 turn(vec3 point, vec4 q) {
    return point + 2.0 * cross(q.xyz, cross(q.xyz, point) + q.w * point);
}

// Keep the same transform for visible geometry, shadows and the overhead cover map.
vec3 placedPosition() {
    if (surface != 12) return vec3(model * vec4(vertexPosition, 1.0));
    vec4 place = placement[2 * gl_InstanceID];
    vec4 rotation = placement[2 * gl_InstanceID + 1];
    return place.xyz - origin + turn(vertexPosition, rotation) * place.w;
}
