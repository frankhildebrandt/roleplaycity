// What the depth of a pool or a fountain lets through.
const vec3 POOL = vec3(0.035, 0.125, 0.115);

// Two drifting wave fields. Mipmaps flatten the slopes with distance before they could flicker.
vec2 waves() {
    vec2 slow = texture(noiseMap, ground(0.031) + time * vec2(0.0042, 0.0027)).ra - 0.5;
    vec2 quick = texture(noiseMap, ground(0.127) + time * vec2(-0.011, 0.0083)).ar - 0.5;
    vec2 small = texture(noiseMap, ground(0.43) + time * vec2(0.031, -0.022)).ra - 0.5;
    return 0.42 * slow + 0.44 * quick + 0.30 * small;
}

// Looking down shows the tinted depth, looking across shows the sky.
vec3 waterColor(vec3 v, float dist, float visible, vec3 depth, vec2 slope) {
    vec3 n = normalize(vec3(slope.x, 1.0, slope.y));
    vec3 ray = reflect(-v, n);
    ray.y = abs(ray.y) + 0.03;
    float edge = fresnel(max(dot(n, v), 0.045));
    vec3 body = depth * (domeLight + 0.45 * sunLight * max(sun.y, 0.0) * visible);
    vec3 image = mirror(normalize(ray), slope * vec2(0.09, 0.16), 1.0, dist);
    vec3 glint = sunLight * highlight(n, v, sun, 0.78) * visible * 0.06;
    return mix(body, image, edge) + glint;
}
