// Signed distance to the lower hem, including the strap under the arch and the knee vent.
float stockingOpening(int cut, vec3 p, bool second, float u) {
    if (cut == 32) return p.y - 0.157 - 0.016 * cos(6.2831853 * u);
    if (cut == 33) {
        float arch = p.z + (second ? 0.103 : 0.083) - 0.42 * p.y;
        return max(p.y - 0.126, 0.024 - abs(arch));
    }
    if (cut == 35) {
        vec2 rear = vec2(0.42 * (0.5 - abs(u)), p.y - 0.539);
        return min(p.y - 0.425, length(rear) - 0.037);
    }
    return 1.0;
}

// Keep the knitted reinforcements on the skin even when boots or trousers cover the relief.
vec3 backbordKnit(int cut, vec3 cloth, vec3 yarn, vec2 at, vec2 pixel, float opening, float edge) {
    float u = at.x, y = at.y;
    float rib = stockingStripe(u * 36.0, 0.24, pixel.x * 36.0);
    if (cut == 28) {
        float heel = y - 0.132 - 0.041 * cos(6.2831853 * u);
        float padding = stockingLine(heel, 0.036, pixel.y + 0.26 * pixel.x);
        return cloth * (1.0 - 0.28 * padding - 0.09 * rib);
    }
    if (cut == 29) {
        float ankle = y + 0.030 * cos(6.2831853 * u);
        float turn = stockingLine(abs(ankle - 0.175) - 0.022, 0.006, pixel.y + 0.19 * pixel.x);
        return mix(cloth * (0.95 + 0.09 * rib), yarn, 0.62 * turn);
    }
    if (cut == 30) {
        float rail = stockingLine(abs(u) - 0.237, 0.022, pixel.x);
        float ankle = stockingLine(y - 0.139, 0.015, pixel.y);
        return mix(cloth * (0.85 + 0.15 * rib), yarn, 0.64 * max(rail, ankle));
    }
    if (cut == 31) {
        float clock = abs(u - 0.25) + abs(y - 0.323) * 1.45;
        float stitch = stockingLine(clock - 0.057, 0.005, pixel.x + 1.45 * pixel.y);
        return mix(cloth, yarn, 0.54 * stitch);
    }
    if (cut == 34) {
        float fold = stockingStripe(u * 18.0, 0.16, pixel.x * 18.0);
        return cloth * (0.84 + 0.17 * fold + 0.07 * rib);
    }
    float binding = stockingLine(opening - 0.011, 0.011, edge);
    float stitch = stockingLine(opening - 0.017, 0.0016, edge);
    return mix(cloth * (1.0 - 0.12 * rib - 0.22 * binding), yarn, 0.65 * stitch);
}
