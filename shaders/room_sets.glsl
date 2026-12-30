// Match the reserved glass palette in klint/window_rooms.lua. Other towns keep their original selection.
int roomStyle() {
    ivec3 rgb = ivec3(round(tint.rgb * 255.0));
    int style = rgb.b - rgb.r - 24;
    if (rgb.r < 40 || rgb.r > 72 || (rgb.r & 7) != 0 || rgb.g != rgb.r + 16) return -1;
    return style >= 0 && style <= 11 ? style : -1;
}

const int bedroom = 4, boardroom = 5, workshop = 6, warehouse = 7, reading = 8, suite = 9, club = 10, stairwell = 11;

// Each flight rises to a half landing behind the central mullion.
vec3 stairs(vec2 p, vec3 wall) {
    float run = clamp(p.x + 1.36, 0.0, 2.72);
    float tread = floor(run / 0.302) * 0.17;
    float rail = p.y - run * 0.56;
    float post = max(abs(rail - 0.46) - 0.53, abs(mod(run, 0.302) - 0.15) - 0.018);
    wall = mix(wall, ink, edgeInk(min(post, abs(rail - 0.96) - 0.032)));
    return mix(wall, vec3(0.27, 0.29, 0.28), edgeInk(p.y - tread));
}

// A high upholstered headboard, paired pillows and a folded runner across the duvet.
vec3 bedding(vec2 p, vec3 wall, vec3 fabric, bool guest) {
    vec2 q = vec2(abs(p.x), p.y);
    float seam = guest ? 0.28 * edgeInk(abs(mod(q.x, 0.24) - 0.12) - 0.012) : 0.0;
    wall = mix(wall, fabric * (0.66 - seam), panel(p, 0.0, 0.8, 1.94, 1.39));
    wall = mix(wall, oak * 0.53, panel(q, 1.15, 0.39, 0.46, 0.78));
    vec2 pillow = abs(q - vec2(0.44, 0.955)) - vec2(0.31, 0.097);
    wall = mix(wall, linen, edgeInk(length(max(pillow, 0.0)) - 0.092));
    wall = mix(wall, linen * (0.77 + 0.21 * smoothstep(0.54, 0.73, p.y)), panel(p, 0.0, 0.46, 1.91, 0.75));
    return mix(wall, fabric, panel(p, 0.0, 0.51, 1.92, 0.27));
}

// A pinboard behind the conference table, with a different set of pinned sheets per room.
vec3 pinboard(vec2 p, vec3 wall, float seed) {
    wall = mix(wall, oak * 0.64, panel(p, 0.0, 1.74, 2.08, 1.04));
    vec2 cell = (p - vec2(0.0, 1.74)) / vec2(0.46, 0.43);
    float pick = grain(floor(cell) + seed);
    vec2 sheet = (fract(cell) - 0.5) * vec2(0.46, 0.43);
    if (abs(cell.x) < 2.0 && abs(cell.y) < 1.0 && pick > 0.21) {
        wall = mix(wall, mix(linen, rust, pick * pick), panel(sheet, 0.0, 0.0, 0.29, 0.35));
        wall = mix(wall, ink, panel(sheet, 0.0, 0.148, 0.035, 0.035));
    }
    return wall;
}

vec3 meetingTable(vec2 p, vec3 wall, vec3 paint) {
    vec2 chair = vec2(mod(p.x + 0.4, 0.8) - 0.4, p.y);
    if (abs(p.x) < 1.2) {
        wall = mix(wall, ink, panel(chair, 0.0, 0.41, 0.086, 0.82));
        wall = mix(wall, paint, panel(chair, 0.0, 0.94, 0.54, 0.64));
    }
    wall = mix(wall, ink, panel(abs(p), 0.98, 0.4, 0.086, 0.8));
    return mix(wall, oak, panel(p, 0.0, 0.81, 2.51, 0.11));
}

// Open steel shelving with a few gaps and taped cartons, repeated in metre-sized bays.
vec3 cartons(vec2 p, vec3 wall, float seed) {
    vec2 cell = p / vec2(0.8, 0.62);
    float pick = grain(floor(cell) + seed);
    vec2 q = fract(cell) * vec2(0.8, 0.62);
    float rack = edgeInk(min(q.x, q.y) - 0.054);
    float height = 0.31 + pick * 0.23;
    float box = panel(q, 0.43, height * 0.5 + 0.05, 0.67, height);
    vec3 card = mix(oak, linen, pick * 0.61);
    card *= 1.0 - 0.35 * edgeInk(abs(q.x - 0.43) - 0.041);
    card = mix(card, linen, panel(q, 0.23, 0.26, 0.17, 0.1));
    wall = mix(wall, card, box * step(0.13, pick));
    return mix(wall, ink, rack);
}

// Bench drill with a hand wheel, chuck and a red tool chest.
vec3 workbench(vec2 p, vec3 wall) {
    wall = mix(wall, ink, panel(p, 0.0, 0.48, 2.17, 0.94));
    wall = mix(wall, oak, panel(p, 0.0, 0.96, 2.31, 0.11));
    wall = mix(wall, rust, panel(p, 0.53, 1.25, 0.69, 0.47));
    wall = mix(wall, ink, panel(p, 0.53, 1.3, 0.7, 0.04));
    wall = mix(wall, ink, panel(p, -0.65, 1.5, 0.103, 1.05));
    wall = mix(wall, ink, panel(p, -0.36, 1.27, 0.65, 0.071));
    wall = mix(wall, ink, panel(p, -0.19, 1.67, 0.07, 0.49));
    wall = mix(wall, vec3(0.14, 0.34, 0.33), panel(p, -0.412, 1.96, 0.74, 0.34));
    return mix(wall, ink, edgeInk(abs(length(p - vec2(-0.49, 1.89)) - 0.14) - 0.033));
}

vec3 speakers(vec2 p, vec3 wall) {
    vec2 q = vec2(abs(p.x) - 0.73, p.y - 1.46);
    wall = mix(wall, ink, panel(q, 0.0, 0.0, 0.62, 1.22));
    float cone = min(length(q - vec2(0.0, 0.28)), 1.46 * length(q + vec2(0.0, 0.27)));
    wall = mix(wall, vec3(0.16, 0.13, 0.22), edgeInk(cone - 0.24));
    return mix(wall, ink, edgeInk(cone - 0.095));
}
