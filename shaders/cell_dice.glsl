// Three repeatable values between zero and one for a square of the ground and a number.
vec3 dice(ivec2 cell, int number) {
    uvec3 v = uvec3(ivec3(cell, number)) * 1664525u + 1013904223u;
    v.x += v.y * v.z; v.y += v.z * v.x; v.z += v.x * v.y;
    v ^= v >> 16u;
    v.x += v.y * v.z; v.y += v.z * v.x; v.z += v.x * v.y;
    return vec3(v & 0xffffu) / 65536.0;
}
