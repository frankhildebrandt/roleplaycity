// All motifs use metres, with the origin on the floor. Filter their edges once in pane space.
float pen;
const vec3 ink = vec3(0.026, 0.036, 0.043), oak = vec3(0.48, 0.28, 0.13);
const vec3 linen = vec3(0.91, 0.84, 0.68), rust = vec3(0.69, 0.18, 0.074);

float edgeInk(float distance) {
    return clamp(0.5 - distance / pen, 0.0, 1.0);
}

float panel(vec2 p, float x, float y, float w, float h) {
    vec2 d = abs(p - vec2(x, y)) - 0.5 * vec2(w, h);
    return edgeInk(max(d.x, d.y));
}

// A woodcut of two headlands against the midnight sun.
vec3 printFrame(vec2 p, vec3 wall) {
    vec3 paint = mix(vec3(0.98, 0.68, 0.39), vec3(0.22, 0.53, 0.60), p.y + 0.22);
    paint = mix(paint, vec3(1.0, 0.91, 0.55), edgeInk(length(p - vec2(-0.15, 0.105)) - 0.083));
    paint = mix(paint, vec3(0.054, 0.22, 0.24), edgeInk(p.y - abs(p.x + 0.11) * 0.48 + 0.12));
    paint = mix(paint, vec3(0.19, 0.41, 0.46), edgeInk(p.y + 0.069));
    paint = mix(paint, ink, edgeInk(p.y + 0.20 + 0.38 * p.x));
    wall *= 1.0 - 0.38 * panel(p, 0.03, -0.047, 0.91, 0.74);
    wall = mix(wall, oak * 0.25, panel(p, 0.0, 0.0, 0.92, 0.74));
    wall = mix(wall, linen, panel(p, 0.0, 0.0, 0.86, 0.68));
    return mix(wall, paint, panel(p, 0.0, 0.0, 0.74, 0.56));
}

// A few sprigs in a tapered pot. The foot sits on the caller's surface.
vec3 herb(vec2 p, vec3 base) {
    vec2 leaf = vec2(abs(p.x) - 0.067, p.y - 0.245);
    vec2 blade = mat2(0.8, 0.6, -0.6, 0.8) * (leaf * vec2(1, -1));
    float stem = panel(p, 0.0, 0.24, 0.012, 0.23);
    float leaves = max(edgeInk(length(blade * vec2(0.45, 1.0)) - 0.044),
                       edgeInk(length(vec2(p.x - 0.017, (p.y - 0.34) * 0.46)) - 0.045));
    base = mix(base, vec3(0.074, 0.24, 0.12), max(leaves, stem));
    float pot = panel(p, 0.0, 0.078, 0.159 + p.y * 0.27, 0.156);
    base = mix(base, rust * (1.0 - p.x * 2.4), pot);
    return mix(base, oak, panel(p, 0.0, 0.159, 0.225, 0.032));
}

vec3 library(vec2 p, vec3 wall) {
    vec2 cell = p * vec2(10.0, 2.5);
    float pick = grain(floor(cell));
    vec2 box = fract(cell);
    vec3 book = mix(vec3(0.10, 0.30, 0.32), mix(rust, linen, pick), fract(4.0 * pick));
    book *= 0.75 + 0.25 * box.x + 0.48 * stripe(box.y - 0.24, 0.035, pen * 2.5);
    vec3 shelf = mix(ink, book, edgeInk(max(abs(box.x - 0.5) - 0.44, box.y - 0.49 - pick * 0.4) * 0.14));
    shelf = mix(shelf, oak, max(edgeInk(mod(p.x, 1.0) - 0.046), edgeInk(0.4 * box.y - 0.042)));
    shelf *= 0.6 + 0.4 * smoothstep(0.0, 0.33, 1.0 - box.y);
    return mix(wall, shelf, panel(p, 0.0, 1.12, 4.0, 2.24));
}

vec3 kitchenette(vec2 p, vec3 wall, vec3 paint) {
    vec2 cell = vec2(mod(p.x, 0.53) - 0.265, p.y);
    float door = max(panel(cell, 0.0, 0.44, 0.52, 0.88), panel(cell, 0.0, 2.01, 0.52, 0.81));
    vec3 shade = paint * (0.66 + 0.34 * step(0.06, mod(p.y, 0.78)));
    wall = mix(wall, shade, door);
    wall = mix(wall, oak, panel(cell, -0.177, 1.20, 0.027, 1.13) * door);
    vec2 grout = abs(fract(p * vec2(4, 8)) - 0.5);
    float joint = edgeInk((0.47 - max(grout.x, grout.y)) * 0.15);
    wall *= 1.0 - 0.18 * joint * panel(p, 0.0, 1.26, 4.6, 0.69);
    wall *= 0.56 + 0.44 * smoothstep(0.0, 0.30, 1.61 - p.y + door);
    wall = mix(wall, oak, panel(p, 0.0, 0.91, 5.0, 0.084));
    vec2 tap = p - vec2(-0.32, 1.18);
    float arc = edgeInk(abs(length(tap) - 0.102) - 0.017) * step(0.0, tap.y);
    wall = mix(wall, ink, max(arc, panel(tap, -0.102, -0.114, 0.034, 0.24)));
    return herb(p - vec2(0.41, 0.951), wall);
}

// A sofa with two angled cushions, an easel, or a writing desk with a monitor on its stand.
vec3 furniture(vec2 p, vec3 wall, int style, vec3 paint) {
    if (style == 0) {
        wall = mix(wall, oak * 0.35, panel(abs(p), 0.94, 0.093, 0.064, 0.186));
        wall = mix(wall, paint * 0.51, panel(p, 0.0, 0.58, 2.26, 0.97 - 0.15 * smoothstep(0.95, 1.14, abs(p.x))));
        wall = mix(wall, paint, panel(abs(p), 0.50, 0.84, 0.98, 0.46));
        vec2 q = vec2(abs(p.x) - 0.52, p.y - 0.87);
        float cushion = panel(mat2(0.94, -0.34, 0.34, 0.94) * q, 0.0, 0.0, 0.46, 0.46);
        wall = mix(wall, (p.x < 0.0 ? rust : linen) * (1.0 - 1.6 * dot(q, q)), cushion);
        return mix(wall, paint, max(panel(p, 0.0, 0.48, 2.25, 0.35), panel(abs(p), 1.01, 0.62, 0.22, 0.43)));
    }
    if (style == 2) {
        vec2 leg = vec2(abs(p.x) + 0.20 * p.y, p.y);
        wall = mix(wall, oak, max(panel(leg, 0.49, 0.83, 0.061, 1.66), panel(p, 0.0, 1.15, 0.084, 2.30)));
        wall = mix(wall, oak * 0.7, panel(p, 0.0, 1.016, 1.12, 0.058));
        vec2 canvas = p - vec2(0.0, 1.414);
        vec3 pigment = mix(linen, rust, edgeInk(length(canvas - vec2(0.11, 0.08)) - 0.16));
        pigment = mix(pigment, paint, edgeInk(canvas.y + 0.12 - 0.27 * canvas.x));
        pigment = mix(pigment, ink, edgeInk(canvas.y + 0.25 + 0.37 * canvas.x));
        return mix(wall, pigment, panel(canvas, 0.0, 0.0, 0.91, 0.74));
    }
    wall = mix(wall, ink, panel(abs(p), 0.84, 0.42, 0.055, 0.84));
    wall = mix(wall, ink, panel(p, 0.0, 0.767, 1.79, 0.087));
    wall = mix(wall, oak * 1.35, panel(p, 0.0, 0.84, 1.86, 0.104));
    if (style == 1) {
        vec2 bowl = p - vec2(0.04, 1.024);
        wall = mix(wall, rust, edgeInk(length(bowl - vec2(-0.051, 0.028)) - 0.065));
        wall = mix(wall, vec3(0.95, 0.49, 0.08), edgeInk(length(bowl - vec2(0.059, 0.017)) - 0.069));
        float rim = max(length(bowl * vec2(1.0, 1.59)) - 0.21, bowl.y);
        return mix(wall, linen * (0.88 + bowl.x), edgeInk(rim));
    }
    p.x += 0.22;
    wall = mix(wall, ink, max(panel(p, 0.0, 1.04, 0.072, 0.30), panel(p, 0.0, 1.32, 0.64, 0.41)));
    wall = mix(wall, vec3(0.04), panel(p, 0.0, 0.911, 0.31, 0.043));
    wall = mix(wall, vec3(0.11, 0.37, 0.47) * (1.8 - 0.58 * p.y), panel(p, 0.0, 1.324, 0.59, 0.35));
    return herb(p - vec2(0.66, 0.892), wall);
}

// A painted shop counter with drawers, small glazed jars and a potted herb.
vec3 counter(vec2 p, vec3 wall, vec3 paint) {
    vec2 drawer = vec2(mod(p.x, 0.60) - 0.30, p.y);
    wall = mix(wall, paint * 0.46, edgeInk(p.y - 0.99));
    wall = mix(wall, paint, panel(drawer, 0.0, 0.58, 0.555, 0.74));
    wall = mix(wall, oak, panel(drawer, 0.0, 0.85, 0.16, 0.048));
    wall = mix(wall, oak * 1.3, edgeInk(abs(p.y - 1.0) - 0.05));
    p.x = mod(p.x + 1.53, 3.06) - 1.53;
    float jar = floor(p.x * 5.0);
    float height = 0.20 + 0.085 * jar;
    vec2 at = vec2(fract(p.x * 5.0) * 0.20 - 0.1, p.y - 1.05);
    if (jar >= 0.0 && jar <= 2.0) {
        wall = mix(wall, linen * (0.6 + 0.23 * jar - 2.0 * at.x), panel(at, 0.0, 0.5 * height, 0.158, height));
        wall = mix(wall, ink, panel(at, 0.0, height, 0.17, 0.031));
        wall = mix(wall, rust, panel(at, 0.0, 0.5 * height, 0.11, 0.07));
    }
    return herb(p - vec2(-0.83, 1.05), wall);
}
