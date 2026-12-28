// The palette holds display values. Light adds up in linear space and is encoded once at the end.
vec3 linear(vec3 color) {
    return color * (color * (color * 0.305306011 + 0.682171111) + 0.012522878);
}

const float exposure = 1.08;

// Film never clips. Follow the brightest channel to keep the hue and let strong light fade a little to white.
// The square root doubles as the display curve.
vec3 display(vec3 light) {
    vec3 x = light * exposure;
    float peak = max(max(x.r, x.g), max(x.b, 0.0001));
    return sqrt(mix(x * ((1.0 - exp(-peak)) / peak), 1.0 - exp(-x), 0.4));
}

// The exact inverse for materials that are mixed in display values. The brightest channel has a closed form,
// two Newton steps from there settle the others.
vec3 undisplay(vec3 color) {
    vec3 y = min(color * color, 0.996);
    float top = max(max(y.r, y.g), max(y.b, 0.0001));
    float peak = -log(1.0 - top);
    float slope = 0.6 * top / peak;
    vec3 x = y * (peak / top);
    for (int i = 0; i < 2; ++i) {
        vec3 fade = 0.4 * exp(-x);
        x += (y - 0.4 + fade - slope * x) / (slope + fade);
    }
    return max(x, 0.0) / exposure;
}

float luma(vec3 color) {
    return dot(color, vec3(0.299, 0.587, 0.114));
}

// Bright strands cover more of the picture when light is blended, dark ones less. Return the share of light
// that looks like the given share of display values in front of a background of this brightness.
float lightCover(vec3 shown, float cover, float behind) {
    float front = luma(shown);
    vec3 tones = vec3(behind, front, mix(behind, front, cover));
    vec3 light = -log(1.0 - min(tones * tones, 0.996));
    float span = light.y - light.x;
    return abs(span) < 0.002 ? cover : clamp((light.z - light.x) / span, 0.0, 1.0);
}
