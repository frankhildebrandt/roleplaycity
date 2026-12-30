// Rain on clear panes. Drops show what lies behind them upside down, like small lenses, and glitter against the light.
// Vehicles bring their own wetness and the state of their wipers, see games/linden/vehicles/wipers.lua. Shop windows and
// doors only get wet where rain falls right now. In the cold no drops stay on any pane. Beyond a few metres single drops are too small and the effect ends.

const float farDrops = 14.0, wiperPeriod = 1.6, parkedAngle = 0.03, wiperSweep = 1.70, unwiped = 99.0;

// Seconds since a blade last passed this place, and a number for the pattern of drops that fell since. The place on a
// windscreen counts metres from the left pivot, followed by the way to the other one and the reach of a blade.
vec2 lastWipe() {
    float state = floor(weathered.z) - 1.0;
    vec2 latest = vec2(unwiped, 0.0);
    if (secondary.y <= 0.0 || state < 0.0) return latest;
    float count = 2.0 * floor(state / 10000.0), clock = mod(state, 10000.0) / 1000.0;
    float now = clock < wiperPeriod ? clock : clock - wiperPeriod;
    for (int i = 0; i < 2; ++i) {
        vec2 arm = uv - vec2(float(i) * secondary.x, 0.0);
        float along = length(arm) / secondary.y, turned = (atan(arm.y, arm.x) - parkedAngle) / wiperSweep;
        if (along < 0.18 || along > 1.0 || turned < 0.0 || turned > 1.0) continue;
        float up = wiperPeriod * acos(1.0 - 2.0 * turned) / 6.2831853, down = wiperPeriod - up;
        vec2 pass = now >= down ? vec2(now - down, count + 2.0) : now >= up ? vec2(now - up, count + 1.0)
                                : vec2(clock < wiperPeriod ? unwiped : now + up, count);
        if (pass.x < latest.x) latest = pass;
    }
    return latest;
}

// Light along a ray in the picture of the last frame. Alpha tells how well that picture knows the direction.
vec4 lastSeen(vec3 ray) {
#ifdef RPC_GPU
    vec4 seen = previousView * vec4(offset + 14.0 * ray, 1.0);
    if (mirrors == 0.0 || seen.w <= 0.1) return vec4(0.0);
    vec2 place = seen.xy / seen.w, inside = 1.0 - smoothstep(0.85, 1.0, abs(place));
    vec3 light = textureLod(echoMap, renderUV(0.5 * clamp(place, -1.0, 1.0) + 0.5), 1.0).rgb;
    return vec4(light, inside.x * inside.y);
#else
    return vec4(0.0);
#endif
}

// What a ray through a drop meets. The plain image only replaces what the last frame does not show.
vec3 behindDrop(vec3 ray, float open) {
    vec4 seen = lastSeen(ray);
    return seen.a >= 1.0 ? seen.rgb : mix(paneImage(ray, open), seen.rgb, seen.a);
}

// The slope of the water on this place and how much of it the drops cover.
vec2 dropsOn(vec3 n, float wet, float falling, inout vec3 bent) {
    float speed = fract(weathered.z), pixel = length(fwidth(rest));
    vec2 wipe = lastWipe();
    float refill = smoothstep(0.0, 2.6, wipe.x), lying = wet * refill * (1.0 - 0.4 * speed);
    Side still = standing(n), moving = driving(n);
    vec2 fresh = still.place + vec2(3.17, 1.73) * mod(wipe.y, 8.0);
    vec3 beads = beadsOn(fresh, 0.017, 0.60 * lying, pixel);
    if (beads.z == 0.0) beads = beadsOn(fresh + 3.3, 0.009, 0.55 * lying, pixel);
    float running = falling * clamp(2.0 * wet, 0.0, 1.0) * refill * refill;
    float falls = (1.0 - speed) * step(abs(n.y), 0.80);
    vec3 down = falls > 0.02 ? falls * runsOn(still.place, 0.55 * running, pixel) : vec3(0.0);
    vec3 back = speed > 0.02 ? speed * runsOn(moving.place, 0.75 * running, pixel) : vec3(0.0);
    bent = rippled(bent, still.place, beads.xy + down.xy);
    bent = rippled(bent, moving.place, back.xy);
    return vec2(length(beads.xy + down.xy + back.xy), max(beads.z, max(down.z, back.z)));
}

// Light and cover of the drops on a pane whose normal points outwards. Both faces show the same ones.
vec4 rainOnPane(vec3 n, vec3 v, float dist) {
    bool vehicle = weathered.z >= 1.0;
    if (raindrops == 0.0 || dist > farDrops || (vehicle && weathered.x <= 0.0)) return vec4(0.0);
    vec2 around = surroundings(n), other = vehicle ? around : surroundings(-n);
    float falling = min(1.0, 2.0 * weather.y) * smoothstep(0.35, 0.75, 1.0 - min(around.y, other.y));
    float wet = vehicle ? weathered.x : 0.6 * falling * (1.0 - cold());
    if (wet <= 0.02) return vec4(0.0);
    vec3 bent = n;
    vec2 drop = dropsOn(restNormal(n), wet, falling, bent);
    if (drop.y <= 0.0) return vec4(0.0);
    vec3 ray = normalize(-v - 1.3 * (bent - n));
    vec3 light = behindDrop(ray, max(around.x, other.x)) * (1.0 - 0.45 * smoothstep(0.35, 0.75, drop.x));
    float against = pow(max(dot(ray, sun), 0.0), 160.0) * 6.0;
    light += sunLight * sunlight(n) * (0.5 * highlight(bent, v, sun, 0.9) + against);
    if (dot(n, v) > 0.0) light += lampLight(vec3(0.0), bent, v, vec3(0.0), 1.0, 0.9);
    return vec4(light, 0.92 * drop.y * (1.0 - smoothstep(0.7 * farDrops, farDrops, dist)));
}

// Lay the rain over the glass. From inside a vehicle only its drops show, nothing else covers the view of the driver.
vec4 rainyPane(vec3 n, vec3 v, float dist) {
    vec4 pane = dot(n, v) > 0.0 ? clearPane(n, v, dist) : vec4(0.0), rain = rainOnPane(n, v, dist);
    float cover = rain.a + (1.0 - rain.a) * pane.a;
    if (cover <= 0.0) discard;
    return vec4((exposed(rain.rgb) * rain.a + pane.rgb * pane.a * (1.0 - rain.a)) / cover, cover);
}
