// Flowers among the blades. The five corners of a blade become the head of a flower at its tip.

// They stand in patches of a few metres and only where the grass may grow tall, see scenery/nature/lawn.lua.
bool blooms(vec2 root, vec3 look, float length) {
    float spot = 0.5 + 0.5 * sin(root.x / 3.1 + 1.7 * sin(root.y / 4.3)) * cos(root.y / 2.7 - root.x / 7.9);
    return fract(look.z * 57.0) < 0.16 * smoothstep(0.28, 0.42, length) * smoothstep(0.35, 0.85, spot);
}

// The five corners of the head around its middle.
vec2 headCorner(int corner) {
    if (corner == 4) return vec2(0.0, 1.0);
    return vec2((corner < 2 ? 0.59 : 0.95) * float(2 * (corner % 2) - 1), corner < 2 ? -0.81 : 0.31);
}

// Move a corner to its place. The head faces the eye and stays at least as wide as a pixel.
vec3 blossom(vec2 at, vec3 toward, float away, float size) {
    vec3 dir = normalize(toward + vec3(0.0, 0.0001, 0.0));
    vec3 right = normalize(vec3(dir.z, 0.0, -dir.x) + vec3(0.0001, 0.0, 0.0));
    return (right * at.x + cross(dir, right) * at.y) * (0.014 + 0.012 * size + 0.0009 * away);
}

// Neighbours share a colour, with a few others in between.
vec3 petals(vec2 root, vec3 look) {
    float kind = fract(0.5 + 0.5 * sin(root.x / 11.0 + 2.0 * sin(root.y / 9.0)) + 0.45 * step(0.75, look.x));
    vec3 color = kind < 0.35 ? vec3(0.93, 0.91, 0.84) : kind < 0.62 ? vec3(0.92, 0.74, 0.18)
               : kind < 0.85 ? vec3(0.55, 0.47, 0.80) : vec3(0.80, 0.27, 0.20);
    return color * (0.88 + 0.2 * look.y);
}

// One petal points into each corner, with a dark or yellow middle between them.
vec3 petalShade(vec3 color, vec2 at) {
    float r = length(at), between = 0.5 - 0.5 * cos(5.0 * atan(at.x, at.y));
    vec3 middle = color.b < 0.25 && color.r > 0.85 ? vec3(0.62, 0.40, 0.12) : vec3(0.86, 0.66, 0.16);
    return mix(middle, color * (1.0 - 0.35 * between * smoothstep(0.2, 0.7, r)), smoothstep(0.28, 0.36, r));
}
