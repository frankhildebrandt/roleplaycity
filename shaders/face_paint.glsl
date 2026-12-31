// Face paint and stuck-on ornaments. The first layer lies below eye make-up and lipstick, the second above it.
// The chosen colour of a motif is zones[5]. `side` is -1 on the right half of the face and 1 on the left half.
const vec3 INK = vec3(0.045, 0.035, 0.042), CHALK = vec3(0.93, 0.92, 0.90);

float star(vec2 p, float radius) {
    const float turn = 1.2566371;
    float angle = atan(p.x, -p.y);
    angle = abs(mod(angle + 0.5 * turn, turn) - 0.5 * turn);
    // The edge leads from a point to the notch beside it.
    vec2 q = length(p) * vec2(sin(angle), cos(angle)) - vec2(0.0, radius);
    vec2 way = 0.42 * radius * vec2(0.587785, 0.809017) - vec2(0.0, radius);
    return dot(q, normalize(vec2(-way.y, way.x)));
}

float heart(vec2 p, float size) {
    p = vec2(abs(p.x), -p.y) / size + vec2(0.0, 0.35);
    float d = p.x + p.y > 1.0 ? length(p - vec2(0.25, 0.75)) - 0.353553
            : min(length(p - vec2(0.0, 1.0)), length(p - 0.5 * max(p.x + p.y, 0.0))) * sign(p.x - p.y);
    return d * size;
}

float diamond(vec2 p, vec2 radius) {
    p = abs(p) / radius;
    return (p.x + p.y - 1.0) * min(radius.x, radius.y) * 0.8;
}

// A line through up to six points, wobbling like one drawn by hand.
float crack(vec2 p, vec2 a, vec2 b, vec2 c, vec2 d, float width) {
    p += 0.9 * vec2(tissue(vec3(p * 0.30, 1.0)), tissue(vec3(p * 0.30, 9.0)));
    return min(stroke(p, a, b, width, 0.8 * width), min(stroke(p, b, c, 0.8 * width, 0.55 * width), stroke(p, c, d, 0.55 * width, 0.05)));
}

// Stones are cut in facets. Each one catches the light of another direction.
vec3 stone(vec3 base, vec2 p, vec2 at, float radius, vec3 tone) {
    vec2 q = p - at;
    float d = length(q) - radius;
    if (d > fine) return base;
    float facet = floor((atan(q.y, q.x) + 3.14159) * 1.2732395);
    float glow = 0.55 + 0.75 * grain(vec3(facet, at)) + 0.5 * step(length(q), 0.42 * radius);
    float cover = fill(d);
    gleam = max(gleam, 2.4 * cover);
    if (cover > glitter) { glitter = cover; sparkle = vec3(grain(vec3(facet, at.yx)), grain(vec3(at, facet)), 0.5) - 0.5; }
    return mix(base, tone * glow, cover);
}

vec3 cover(vec3 base, vec3 paint, float mask) {
    return mix(base, paint, 0.93 * clamp(mask, 0.0, 1.0));
}

// Paint dries with streaks of the brush and thins out at the hairline.
float brushed(vec2 q) {
    float face = (1.0 - smoothstep(88.0, 108.0, abs(q.x))) * smoothstep(745.0, 768.0, q.y) * (1.0 - smoothstep(955.0, 972.0, q.y));
    return face * (0.90 + 0.22 * tissue(vec3(q * vec2(0.11, 0.55), 4.0)));
}

vec3 skull(vec3 base, vec2 p, vec2 q, float value) {
    float bone = brushed(q);
    vec3 paint = CHALK * value;
    paint *= 1.0 - 0.55 * (1.0 - smoothstep(0.0, 11.0, stroke(p, vec2(38.0, 896.0), vec2(78.0, 868.0), 4.0, 7.0)));
    paint *= 1.0 - 0.40 * smoothstep(60.0, 88.0, p.x) * (1.0 - smoothstep(800.0, 850.0, p.y));
    base = cover(base, paint, bone);
    float dark = fill(length((p - vec2(33.0, 837.0)) / vec2(1.0, 0.86)) - 19.5 - 2.0 * tissue(vec3(p * 0.12, 2.0)));
    dark = max(dark, fill(max(stroke(p, vec2(4.5, 868.0), vec2(5.5, 879.0), 2.0, 5.4), 1.4 - p.x)));
    // Teeth from ear to ear. The line between the jaws follows the mouth and rises in the cheeks.
    float bite = 902.0 - 0.0040 * p.x * p.x, away = p.y - bite;
    float reach = 1.0 - smoothstep(50.0, 56.0, p.x);
    float tall = mix(13.0, 6.0, smoothstep(0.0, 52.0, p.x));
    float gap = abs(fract(p.x / 6.4 + 0.5) - 0.5) * 6.4;
    dark = max(dark, reach * fill(max(abs(away) - tall, gap - 0.55 - 0.05 * abs(away))));
    dark = max(dark, reach * fill(abs(away) - 0.9));
    dark = max(dark, fill(crack(q, vec2(9.0, 762.0), vec2(5.0, 778.0), vec2(12.0, 788.0), vec2(8.0, 802.0), 0.7)));
    dark = max(dark, fill(crack(q, vec2(-62.0, 790.0), vec2(-54.0, 800.0), vec2(-58.0, 810.0), vec2(-50.0, 816.0), 0.6)));
    return cover(base, INK * value, dark * smoothstep(0.2, 0.6, bone));
}

vec3 facePaint(vec3 base, vec2 p, int motif, float side, float value, int layer) {
    vec2 q = vec2(side * p.x, p.y);
    vec3 paint = zones[5].rgb * value;
    bool left = side > 0.0;
    if (layer == 0) {
        if (motif == 8) base = cover(base, CHALK * value, brushed(q));
        if (motif == 9) {
            // Lozenges on one half, plain white on the other one.
            base = cover(base, CHALK * value, brushed(q));
            vec2 grid = vec2(p.x / 13.0 + p.y / 21.0, p.x / 13.0 - p.y / 21.0);
            float check = mod(floor(grid.x) + floor(grid.y), 2.0);
            if (left) base = cover(base, mix(paint, INK * value, check), brushed(q));
        }
        if (motif == 10 || (motif == 11 && left)) base = skull(base, p, q, value);
        if (motif == 12) {
            base = cover(base, CHALK * value, brushed(q));
            float eye = length((p - vec2(34.0, 838.0)) / vec2(1.0, 0.72)) - 17.0;
            float ragged = 2.0 * tissue(vec3(p * 0.16, 6.0));
            eye = min(eye, stroke(p, vec2(33.0, 838.0), vec2(36.0, 794.0), 10.0, 0.1));
            eye = min(eye, stroke(p, vec2(36.0, 840.0), vec2(41.0, 893.0), 9.0, 0.1));
            eye = min(eye, stroke(p, vec2(42.0, 838.0), vec2(80.0, 826.0), 8.0, 0.1));
            base = cover(base, INK * value, fill(eye + ragged));
        }
        if (motif == 15) {
            // The web spans from the outer corner of one eye.
            vec2 d = (p - vec2(44.0, 838.0)) * vec2(mix(0.55, 1.0, smoothstep(44.0, 70.0, p.x)), 1.0);
            float r = length(d), angle = atan(d.y, d.x) * 12.0 / 6.2831853;
            float spoke = abs(fract(angle) - 0.5);
            float ring = r / (1.0 + 0.09 * cos(fract(angle) * 6.2831853)) / 7.5;
            float line = min(r * (0.5 - spoke) * 0.5236, abs(fract(ring) - 0.5) * 7.5 + (ring < 0.7 ? 9.0 : 0.0));
            float shape = step(-0.4, d.x + 0.6 * abs(d.y)) * (1.0 - smoothstep(38.0, 41.0, r));
            if (left) base = cover(base, paint, shape * fill(line - 0.36));
        }
        if (motif == 17) {
            // Printing dots, a contour and one tear.
            vec2 grid = mat2(0.7071, -0.7071, 0.7071, 0.7071) * q / 4.6;
            float dots = fill((length(fract(grid) - 0.5) - 0.30) * 4.6) * (1.0 - smoothstep(0.5, 1.4, fine));
            float shade = smoothstep(8.0, 34.0, p.x) * (1.0 - smoothstep(-3.0, 0.0, lipEdge(p)));
            base = cover(base, paint, 0.85 * dots * shade * step(p.y, 952.0) * step(760.0, p.y));
        }
        if (motif == 19) {
            // Staggered scales on the temples and cheekbones.
            vec2 cell = p / vec2(7.0, 5.2);
            float odd = mod(floor(cell.y), 2.0);
            vec2 local = vec2(fract(cell.x + 0.5 * odd) - 0.5, fract(cell.y));
            float rim = length(vec2(local.x * 7.0, (local.y) * 5.2 - 1.0));
            float place = max(smoothstep(48.0, 62.0, p.x + 0.35 * abs(p.y - 846.0) * step(p.y, 846.0)) * (1.0 - smoothstep(878.0, 896.0, p.y + 0.2 * (p.x - 60.0))), 0.0);
            place *= smoothstep(772.0, 790.0, p.y) * smoothstep(-0.35, 0.25, place - 0.5 * grain(vec3(floor(cell), 3.0)));
            vec3 tone = mix(paint, zones[5].bgr * value, 0.35 * grain(vec3(floor(cell + vec2(0.5 * odd, 0.0)), 8.0)));
            base = cover(base, tone * (0.65 + 0.12 * rim), 0.85 * place);
            shine(1.8, place);
        }
        if (motif == 22) {
            // Two pairs of wings spread from the eyes.
            float upper = length((p - vec2(56.0, 822.0)) * mat2(0.86, -0.50, 0.50, 0.86) / vec2(1.0, 0.56)) - 27.0;
            float lower = length((p - vec2(50.0, 858.0)) * mat2(0.86, 0.50, -0.50, 0.86) / vec2(1.0, 0.62)) - 16.0;
            float wing = min(upper, lower), rim = wing + 3.4;
            float vein = abs(fract(atan(p.y - 840.0, p.x - 22.0) * 4.6) - 0.5) * length(p - vec2(22.0, 840.0)) * 0.22;
            base = cover(base, mix(paint, 0.35 * paint + 0.65 * CHALK * value, smoothstep(-26.0, -6.0, wing) * 0.6), fill(wing));
            float dark = fill(wing) * max(fill(-rim), fill(vein - 0.42) * step(-24.0, wing));
            base = cover(base, INK * value, dark);
            base = cover(base, CHALK * value, fill(wing) * fill((length(fract(p / 5.0) - 0.5) - 0.16) * 5.0) * smoothstep(-3.0, -2.6, wing) * step(wing, -0.9));
            shine(0.6, fill(wing));
        }
        return base;
    }
    if (motif == 1) {
        for (int i = 0; i < 6; i++) {
            float t = float(i) / 5.0, x = mix(26.0, 53.0, t);
            base = stone(base, p, vec2(x, 847.5 - 7.0 * t * t + 2.4 * sin(3.14159 * t)), i == 2 ? 1.5 : 1.1, zones[5].rgb);
        }
        base = stone(base, p, vec2(20.0, 843.0), 1.3, zones[5].rgb);
        base = stone(base, p, vec2(59.0, 836.0), 1.7, zones[5].rgb);
    }
    if (motif == 2) {
        float below = p.y - lowerRim(clamp(p.x, 20.0, 44.0));
        float fall = between(p.x, 20.0, 28.0, 44.0, 52.0) * smoothstep(0.0, 2.0, below) * (1.0 - smoothstep(4.0, 34.0, below + 9.0 * tissue(vec3(p.x * 0.4, 0.0, 2.0))));
        vec2 cell = floor(p * 0.9);
        float flake = step(1.0 - 0.95 * fall, grain(vec3(cell, 5.0)));
        flakes(p, 0.9, flake * step(0.02, fall));
        base = cover(base, paint * (0.8 + 0.6 * grain(vec3(cell, 6.0))), 0.95 * flake);
    }
    if (motif == 3) {
        float d = min(star(p - vec2(54.0, 855.0), 6.0), min(star(p - vec2(65.0, 846.0), 4.2), star(p - vec2(43.0, 859.0), 3.4)));
        base = cover(base, paint, fill(d));
        shine(0.7, fill(d));
    }
    if (motif == 4) {
        float d = heart(p - vec2(54.0, 857.0), 7.0);
        base = cover(base, paint, fill(d));
    }
    if (motif == 5) {
        vec2 cell = floor(p / 5.0), at = (cell + 0.25 + 0.5 * vec2(grain(vec3(cell, 1.0 + side)), grain(vec3(cell, 2.0)))) * 5.0;
        float place = (1.0 - smoothstep(0.75, 1.0, length((p - vec2(22.0, 858.0)) / vec2(46.0, 14.0))));
        float size = 0.55 + 0.7 * grain(vec3(cell, 4.0));
        float dot = fill(length(p - at) - size) * step(0.35, grain(vec3(cell, 7.0))) * step(0.3, place);
        base = cover(base, paint, dot);
        shine(1.2, dot);
    }
    if (motif == 6) base = cover(base, paint, fill(max(abs(p.y - 855.0 - 0.10 * (p.x - 42.0)) - 4.2 - 0.7 * tissue(vec3(p * 0.5, 1.0)), abs(p.x - 43.0) - 15.0)));
    if (motif == 7) {
        float ragged = 5.0 * tissue(vec3(p * vec2(0.05, 0.4), 1.0));
        base = cover(base, paint, fill(max(abs(p.y - 837.0 + 0.05 * p.x) - 14.0 + 0.4 * ragged, p.x - 84.0 + 3.0 * ragged)));
    }
    if (motif == 8) {
        float eye = min(diamond(p - vec2(34.0, 838.0), vec2(9.0, 36.0)), 9.0);
        base = cover(base, paint, fill(eye));
        vec3 red = vec3(0.80, 0.07, 0.08) * value;
        float nose = length((p - vec2(0.0, 871.0)) / vec2(1.0, 0.92)) - 13.0;
        base = cover(base, red, fill(nose));
        shine(1.6, fill(nose));
        float smile = length((p - vec2(0.0, 908.0 - 0.0065 * p.x * p.x)) / vec2(1.0, 0.36)) - 42.0;
        base = cover(base, red, fill(smile) * (1.0 - fill(abs(lipEdge(p)) - 0.5)));
        base = cover(base, INK * value, max(fill(abs(smile) - 0.6), 0.9 * fill(abs(lipEdge(p)) - 0.4)));
    }
    if (motif == 9) {
        float tear = stroke(p, vec2(34.0, 851.0), vec2(34.0, 860.0), 0.2, 2.8);
        if (!left) base = cover(base, INK * value, max(fill(tear), fill(diamond(p - vec2(34.0, 838.0), vec2(6.0, 30.0))) * (1.0 - fill(diamond(p - vec2(34.0, 838.0), vec2(4.6, 27.0))))));
        base = cover(base, (left ? INK : vec3(0.72, 0.05, 0.09)) * value, smoothstep(-0.6, 0.6, lipEdge(p)));
    }
    if (motif == 12) {
        float mouth = min(-lipEdge(p), stroke(p, vec2(17.0, 903.0), vec2(34.0, 918.0), 2.4, 0.1));
        base = cover(base, INK * value, fill(min(mouth, stroke(p, vec2(12.0, 918.0), vec2(13.0, 936.0), 2.0, 0.1))));
    }
    if (motif == 13) {
        float nose = max(length((p - vec2(0.0, 873.0)) / vec2(1.25, 1.0)) - 7.5, 0.62 * p.x + p.y - 881.5);
        float ink = max(fill(nose), fill(max(p.x - 0.55, abs(p.y - 887.0) - 7.5)));
        for (int i = 0; i < 3; i++) {
            float y = 884.0 + 5.0 * float(i);
            ink = max(ink, fill(stroke(p, vec2(29.0, y), vec2(74.0, y - 13.0 + 9.0 * float(i)), 0.75, 0.05)));
            ink = max(ink, fill(length(p - vec2(17.0 + 4.0 * float(i % 2), 882.5 + 3.8 * float(i))) - 0.85));
        }
        base = cover(base, paint, ink);
    }
    if (motif == 14) {
        // Rosettes along the hairline and the outer cheeks. A broken ring encloses a lighter spot.
        float row = floor(p.y / 10.0), shift = 0.5 * mod(row, 2.0) + 0.25 * grain(vec3(row, 1.0, 4.0));
        vec2 cell = vec2(floor(p.x / 11.5 + shift), row);
        vec2 at = (cell + vec2(0.36, 0.34) + vec2(0.28, 0.32) * vec2(grain(vec3(cell, 1.0)), grain(vec3(cell, 2.0))) - vec2(shift, 0.0)) * vec2(11.5, 10.0);
        vec2 d = p - at;
        float place = max(smoothstep(50.0, 66.0, p.x), (1.0 - smoothstep(786.0, 802.0, p.y - 0.15 * p.x))) * step(762.0, p.y) * step(p.y, 920.0) * step(p.x, 104.0);
        float size = 2.1 + 1.9 * grain(vec3(cell, 3.0)), r = length(d * vec2(1.0, 1.25)) + 1.1 * tissue(vec3(p * 0.42, 5.0));
        float gap = step(0.0, sin(3.0 * atan(d.y, d.x) + 6.3 * grain(vec3(cell, 9.0))) + 0.62);
        float shown = step(0.5, place * (0.55 + 0.6 * grain(vec3(cell, 6.0))));
        base = cover(base, paint, 0.75 * shown * fill(r - size));
        base = cover(base, INK * value, shown * gap * fill(abs(r - size) - 0.85));
    }
    if (motif == 15 && left) {
        // A spider hangs from the web.
        float ink = fill(max(p.x - 60.9, max(60.3 - p.x, abs(p.y - 884.0) - 9.0)));
        vec2 body = p - vec2(60.6, 896.0);
        ink = max(ink, max(fill(length(body / vec2(0.85, 1.0)) - 2.9), fill(length(body + vec2(0.0, -3.7)) - 1.6)));
        for (int i = 0; i < 4; i++) {
            float a = -2.6 + 1.9 * float(i), x = abs(body.x);
            ink = max(ink, fill(min(stroke(vec2(x, body.y), vec2(1.0, 1.4), vec2(5.2, a), 0.35, 0.3), stroke(vec2(x, body.y), vec2(5.2, a), vec2(7.0, a + 3.2), 0.3, 0.05))));
        }
        base = cover(base, paint, ink);
    }
    if (motif == 16) {
        // The mouth reaches up into the cheeks and is sewn shut.
        float line = 902.5 - 0.0042 * p.x * p.x, ink = fill(max(abs(p.y - line) - 0.75, p.x - 54.0));
        float gap = abs(fract(p.x / 7.5 + 0.5) - 0.5) * 7.5 + 0.10 * abs(p.y - line);
        ink = max(ink, fill(max(max(gap - 0.55, abs(p.y - line) - 6.5), p.x - 52.0)));
        base *= mix(vec3(1.0), vec3(0.86, 0.60, 0.58), 0.7 * (1.0 - smoothstep(0.0, 9.0, max(abs(p.y - line) - 1.0, p.x - 52.0))));
        base = cover(base, paint, ink);
    }
    if (motif == 17) {
        float ink = fill(abs(length((p - vec2(-6.0, 852.0)) / vec2(0.82, 1.0)) - 98.0) - 1.2) * step(872.0, p.y);
        ink = max(ink, left ? fill(stroke(p, vec2(9.0, 846.0), vec2(13.0, 872.0), 0.2, 0.9)) : 0.0);
        ink = max(ink, fill(abs(lipEdge(p)) - 0.6));
        base = cover(base, INK * value, ink);
        if (left) {
            float tear = min(stroke(p, vec2(37.0, 847.0), vec2(38.0, 862.0), 0.2, 4.4), length(p - vec2(38.0, 863.0)) - 4.4);
            base = cover(base, vec3(0.42, 0.74, 0.95) * value, fill(tear));
            base = cover(base, INK * value, fill(abs(tear) - 0.55));
            base = cover(base, CHALK * value, fill(length(p - vec2(39.8, 861.5)) - 1.0));
            shine(1.2, fill(tear));
        }
    }
    if (motif == 18) {
        float seam = crack(q, vec2(24.0, 758.0), vec2(16.0, 786.0), vec2(26.0, 806.0), vec2(13.0, 832.0), 1.1);
        seam = min(seam, crack(q, vec2(13.0, 828.0), vec2(18.0, 850.0), vec2(38.0, 866.0), vec2(34.0, 890.0), 0.95));
        seam = min(seam, crack(q, vec2(33.0, 862.0), vec2(56.0, 860.0), vec2(70.0, 874.0), vec2(90.0, 868.0), 0.85));
        seam = min(seam, crack(q, vec2(20.0, 796.0), vec2(38.0, 800.0), vec2(54.0, 788.0), vec2(74.0, 794.0), 0.75));
        seam = min(seam, crack(q, vec2(-70.0, 912.0), vec2(-48.0, 904.0), vec2(-38.0, 918.0), vec2(-20.0, 936.0), 0.9));
        base *= 1.0 - 0.35 * (1.0 - smoothstep(0.2, 1.6, seam));
        base = cover(base, paint * (1.0 + 0.5 * tissue(vec3(p * 0.6, 3.0))), fill(seam));
        shine(2.4, fill(seam));
    }
    if (motif == 20) {
        float drop = left ? 33.0 : 19.0;
        float run = min(stroke(p, vec2(19.0, 905.0), vec2(21.0, 912.0 + drop), 0.55, 0.95), length(p - vec2(21.0, 912.0 + drop)) - 1.35);
        run = min(run, stroke(p, vec2(10.0, 921.0), vec2(10.5, 921.0 + (left ? 9.0 : 16.0)), 0.5, 0.8));
        base = cover(base, paint, max(fill(run), 0.85 * smoothstep(-0.8, 1.2, lipEdge(p))));
        shine(1.8, fill(run));
        base *= mix(vec3(1.0), vec3(0.62, 0.40, 0.42), 0.75 * spot(p, vec2(34.0, 845.0), vec2(22.0, 13.0)));
    }
    if (motif == 21 && left) {
        // A bolt from the forehead across the eye to the cheek.
        vec2 b = p - vec2(38.0, 838.0);
        float shift = b.y < -6.0 ? 5.0 : (b.y < 12.0 ? 0.0 : -5.0);
        float line = abs(b.x + 0.42 * b.y + shift) - (b.y < -6.0 ? mix(9.0, 6.0, (b.y + 60.0) / 54.0) : (b.y < 12.0 ? 7.5 : mix(6.0, 0.0, (b.y - 12.0) / 38.0)));
        float bolt = max(0.9 * line, max(-52.0 - b.y - 0.3 * b.x, b.y - 48.0));
        base = cover(base, vec3(0.16, 0.42, 0.78) * value, fill(bolt - 2.0));
        base = cover(base, paint, fill(bolt));
        shine(0.6, fill(bolt));
    }
    if (motif == 23) {
        // Three stripes on each cheek.
        float t = (p.y - 862.0 + 0.12 * (p.x - 52.0)) / 5.0;
        float bar = floor(t + 1.5);
        float shape = fill(max(abs(t) - 1.5, 0.0) * 5.0 + max(abs(p.x - 54.0) - 12.0 - 0.8 * tissue(vec3(p * 0.7, 2.0)), 0.0) - 0.1);
        base = cover(base, bar == 1.0 ? CHALK * value : paint, shape);
    }
    return base;
}
