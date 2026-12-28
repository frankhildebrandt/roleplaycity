// Droplets that a breaking wave throws up, drawn as soft puffs with the light around them.
vec4 sprayColor() {
    float away = length((uv - vec2(0.0, 0.36)) * vec2(1.0, 1.35));
    float puff = 1.0 - smoothstep(0.02, 0.42, away);
    vec3 light = 1.05 * domeLight + 0.20 * sunLight;
    float haze = hazeAt(length(offset)).g;
    return developed(display(mix(light, airLight, haze)), tint.a * puff, airLight);
}
