// Repaint the water inside a ring wave with the slope of that wave, so it bends the same image as the pool around it.
vec4 rippleColor(vec3 v, float dist, float visible) {
    float radius = length(uv);
    vec2 outer = vec2(radius - 0.80, 0.13), inner = vec2(radius - 0.48, 0.11);
    vec2 crest = vec2(outer.x / outer.y, inner.x / inner.y), swell = exp(-crest * crest);
    float slope = 1.25 * crest.x * swell.x + 0.75 * crest.y * swell.y;
    vec3 rgb = waterColor(v, dist, visible, POOL, 0.8 * waves() + slope * uv / max(radius, 0.01));
    return vec4(rgb, tint.a * min(1.6 * (swell.x + 0.7 * swell.y), 1.0) * smoothstep(1.0, 0.94, radius));
}

// A drop is a small lens. Each one shows another part of the bright sky or the dark ground and flares before the sun.
vec4 dropColor(vec3 v, float visible) {
    float body = 1.0 - length(vec2(1.7320508 * uv.x, 3.0 * uv.y - 1.0)), glitter = fract(sin(secondary.x * 913.7) * 4375.85);
    vec3 light = domeLight * (0.30 + 0.75 * glitter);
    light += sunLight * visible * (0.10 + 0.55 * glitter * glitter + 1.5 * pow(max(dot(-v, sun), 0.0), 8.0));
    light += lampLight(vec3(0.35 + 0.5 * glitter), vec3(0, 1, 0), v, vec3(0.0), 0.0, 0.0);
    return vec4(light, tint.a * smoothstep(0.0, 0.6, body));
}

vec4 fountainColor() {
    float dist = length(offset), visible = sunlight(vec3(0, 1, 0));
    vec3 v = -offset / dist;
    vec4 water = tint.b > 0.5 ? rippleColor(v, dist, visible) : dropColor(v, visible);
    if (water.a < 0.004) discard;
    vec3 haze = hazeAt(dist);
    return developed(display(mix(water.rgb, airColor(-v), haze)), water.a, airLight);
}
