uniform sampler2D reflectionMap;

float highlightPower(float gloss) {
    return exp2(2.0 + 9.0 * gloss);
}

// Blinn's half vector stretches highlights toward the viewer, like lamps on a real wet street.
float blinn(vec3 n, vec3 v, vec3 l, float sharp) {
    return pow(max(dot(n, normalize(v + l)), 0.0), sharp) * (sharp + 8.0) * 0.0398;
}

float highlight(vec3 n, vec3 v, vec3 l, float gloss) {
    return blinn(n, v, l, highlightPower(gloss));
}

float fresnel(float facing) {
    float edge = 1.0 - clamp(facing, 0.0, 1.0);
    float squared = edge * edge;
    return 0.02 + 0.98 * squared * squared * edge;
}

// The rough grain under a film of water always has facets that turn away, so wet ground mirrors more than a lake.
float wetFresnel(float facing) {
    return 0.05 + 0.95 * pow(1.0 - clamp(facing, 0.0, 1.0), 3.6);
}

// In town low rays do not reach the sky but the other side of the street.
vec3 opposite(vec3 sky, vec3 ray, float town) {
    vec3 walls = 0.30 * domeLight + 0.10 * sunLight;
    return mix(sky, walls, town * (1.0 - smoothstep(0.02, 0.20, ray.y)));
}

// The open sky without single clouds.
vec3 skyMirror(vec3 ray, float town) {
    return opposite(mix(airColor(ray), zenithLight, 1.0 - exp(-4.0 * max(ray.y, 0.0))), ray, town);
}

// Close enough for a blurred image that was stored in display values.
vec3 storedLight(vec3 color, bool light) {
    return light ? color : -log(1.0 - min(color * color, 0.99)) / exposure;
}

// The mirrored view already reverses vertical NDC. Convert the final tap, including distortion.
vec3 reflectionAt(vec2 uv) {
    return texture(reflectionMap, renderUV(uv)).rgb;
}

// The mirror image is only valid on its own level. Everything else reflects the plain sky.
vec3 mirror(vec3 ray, vec2 shift, float blur, float dist) {
    vec3 sky = skyMirror(ray, reflectionPlane.y > 0.0 ? 0.0 : 0.6);
    float rough = 0.02 + 0.10 * max(blur - 0.5, 0.0);
    if (reflectionPlane.y <= 0.0) return withEcho(sky, ray, rough);
    float level = 1.0 - smoothstep(0.06, 0.30, abs(position.y - reflectionPlane.x));
    float range = 1.0 - smoothstep(45.0, 80.0, dist);
    if (level * range <= 0.0) return withEcho(sky, ray, rough);
    // Only nearby reflective surfaces need the projected coordinates.
    vec3 screen = (viewProjection * vec4(offset, 1.0)).xyw;
    vec2 st = screen.xy / screen.z * vec2(0.5, -0.5) + 0.5 + shift;
    vec2 spread = vec2(0.0012, 0.0060) * blur;
    vec3 image = 0.4 * reflectionAt(st);
    image += 0.2 * (reflectionAt(st - spread) + reflectionAt(st + spread));
    image += 0.1 * (reflectionAt(st - 2.2 * spread) + reflectionAt(st + 2.2 * spread));
    return mix(sky, storedLight(image, reflectionPlane.y > 1.5), level * range);
}
