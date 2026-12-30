// A falling drop as a triangle around an ellipse, which dropColor in fountain.glsl draws.
const float GRAVITY = 9.81;

// Fast drops blur to streaks along their path. Move the corner and return the share of a pixel that the drop fills.
float streak(vec2 corner, vec3 speed, float size, inout vec3 point) {
    vec3 view = eye - origin - point;
    float quick = max(length(speed), 0.01), away = length(view);
    vec3 along = speed / quick;
    vec3 aside = cross(along, view / max(away, 0.05));
    aside /= max(length(aside), 0.05);
    float width = max(size, 0.0006 * away);
    point += aside * corner.x * 1.7320508 * width + along * (3.0 * corner.y - 1.0) * max(0.013 * quick, 1.3 * width);
    return size / width;
}

// A flat triangle around a circle on the ground. Inside of it the circle has a radius of one.
vec3 flatDisc(vec2 corner, float radius, out vec2 inside) {
    inside = vec2(1.7320508 * corner.x, 1.0 - 3.0 * corner.y);
    return vec3(inside.x, 0.0, inside.y) * radius;
}
