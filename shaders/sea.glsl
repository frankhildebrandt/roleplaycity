// Sand below shallow water, damp like the beach next to it and lit by moving caustics.
vec3 seaBed(float dist, float depth, float visible) {
    vec3 sand = vec3(0.835, 0.773, 0.596), up = vec3(0.0, 1.0, 0.0);
    Finish finish = Finish(up, 0.0, 1.0);
    vec2 weights = vec2(1.0, 0.0);
    openGround(dist, 1.0, weights, sand, finish);
    vec2 drift = time * vec2(0.013, 0.009);
    float net = abs(texture(noiseMap, ground(0.11) + drift).r + texture(noiseMap, ground(0.13) - drift).r - 1.0);
    float caustic = exp2(-22.0 * net) * smoothstep(0.08, 0.5, depth) * exp2(-0.6 * depth);
    vec3 light = ambientLight(up, 1.0) + sunLight * visible * max(sun.y, 0.0) * (0.92 + 1.1 * caustic);
    return 0.42 * linear(max(sand, 0.0)) * light;
}

// Foam rides on the front of a broken wave, trails behind it and streaks the crests of a rough sea.
float seaFoam(Surf surf, vec3 open, vec2 state, float offshore, float exposure) {
    float since = surf.phase - surf.front;
    float roller = since < 0.0 ? smoothstep(0.30, 0.75, surf.phase / surf.front)
                               : 0.62 * exp2(-22.0 * since) + 0.38 * exp2(-3.0 * since);
    float ragged = 0.70 + 0.9 * (noiseOn(level, 0.047).a - 0.35);
    float trail = 0.95 * surf.broken * roller * ragged * smoothstep(0.0, 5.0, offshore);
    float patches = noiseOn(level, 0.052).a - 0.5 + 0.8 * (noiseOn(level, 0.0071).r - 0.5);
    float cap = smoothstep(0.62, 1.55, open.x + 2.2 * patches) * smoothstep(0.35, 0.9, state.y) * exposure;
    float apron = surfApron(position.xz) * exp2(-0.22 * offshore);
    return lace(clamp(max(trail, max(0.62 * cap, apron)), 0.0, 1.0), foamDrift()) * smoothstep(0.05, 0.25, exposure);
}

// Looking down shows the bed or the tinted depth, looking across shows the sky.
vec3 seaColor(vec3 v, float dist) {
    vec2 inland = 2.0 * tint.rg - 1.0, state = seaState(weather);
    float exposure = tint.b, offshore = max(-uv.x, 0.0), depth = max(position.y - uv.y, 0.0);
    float pixel = max(length(stepX.xz), length(stepY.xz)), share = exposure * openShare(offshore);
    vec3 open = openWaves(position.xz, state, pixel);
    Surf surf = shoreWave(position.xz, offshore, surfPower(state.x, exposure));
    float shown = 1.0 - smoothstep(4.0, 14.0, pixel);
    vec2 chop = waves() * mix(0.30, 1.35, state.y) * mix(0.45, 1.0, exposure) * smoothstep(0.0, 0.6, depth);
    vec4 rings = rippleAt(position.xz, pixel);
    chop += rings.xy * smoothstep(0.0, 0.1, depth);
    vec2 slope = share * open.yz + inland * surf.slope * shown + chop;
    vec3 n = normalize(vec3(-slope.x, 1.0, -slope.y)), up = vec3(0.0, 1.0, 0.0);
    float visible = sunlight(up), facing = max(dot(n, v), 0.045 + 0.13 * state.y);

    vec3 day = domeLight + 0.45 * sunLight * max(sun.y, 0.0) * visible;
    vec3 tone = mix(vec3(0.012, 0.075, 0.095), vec3(0.030, 0.070, 0.075), state.y);
    tone = mix(vec3(0.040, 0.150, 0.135), tone, smoothstep(4.0, 90.0, offshore));
    float crest = max(share * open.x + surf.height, 0.0);
    tone += vec3(0.010, 0.085, 0.070) * crest * (0.4 + pow(max(dot(-v, sun), 0.0), 3.0));
    vec3 through = exp(-1.7 * depth * vec3(1.15, 0.40, 0.42));
    vec3 body = tone * day;
    if (through.g > 0.02) body = mix(body, seaBed(dist, depth, visible), through);
    body *= gathered(rings.xy, visible);

    vec3 ray = reflect(-v, n);
    ray.y = abs(ray.y) + 0.03;
    vec3 image = mirror(normalize(ray), chop * vec2(0.09, 0.16), 1.0, dist);
    // A closed cloud cover is brightest overhead, which gives grey waves their relief.
    image *= 1.0 + 0.8 * weather.x * (min(ray.y, 0.8) - 0.30);
    vec3 rgb = mix(body, image, mix(0.92 * wetFresnel(facing), fresnel(facing), smoothstep(0.0, 0.25, depth)));
    float foam = max(seaFoam(surf, open, state, offshore, exposure), lace(rings.a, foamDrift()));
    rgb = mix(rgb, spume(foam) * (ambientLight(up, 1.0) + 0.9 * sunLight * visible * max(dot(n, sun), 0.0)), 0.93 * foam);
    rgb += sunLight * highlight(n, v, sun, 0.78) * visible * 0.06 * (1.0 - foam);
    if (skySun.w > 0.0 && dist < 120.0) rgb += lampLight(SPUME * foam, n, v, vec3(0.0), 1.0 - foam, 0.80);
    return rgb;
}
