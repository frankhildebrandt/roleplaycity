// Finds what a smooth surface mirrors by following the ray through the picture of the last frame. Whatever that
// picture does not show stays with the plain mirror image of the caller, so alpha tells how much was found.
#ifdef RPC_GPU
uniform sampler2D echoMap;      // light and distance of the last frame at half the size, see echo.fs

const int strides = 16, halvings = 5;
const float farthest = 700.0;

float distanceSeen(vec2 uv) {
    ivec2 size = textureSize(echoMap, 0);
    return texelFetch(echoMap, clamp(ivec2(renderUV(uv) * vec2(size)), ivec2(0), size - 1), 0).a;
}

// A place between two ends of the ray, each given on the screen with its inverse distance. Returns the distance.
vec3 waypoint(vec3 start, vec3 end, float share) {
    vec3 point = mix(start, end, share);
    return vec3(point.xy * 0.5 + 0.5, 1.0 / point.z);
}

// Halve the last stride until the ray meets the surface that it passed. Return a share below zero when it passed
// behind something in the foreground instead.
float meeting(vec3 start, vec3 end, float before, float after) {
    for (int i = 0; i < halvings; ++i) {
        float middle = 0.5 * (before + after);
        vec3 point = waypoint(start, end, middle);
        if (point.z > distanceSeen(point.xy)) after = middle; else before = middle;
    }
    vec3 point = waypoint(start, end, after);
    return point.z - distanceSeen(point.xy) < 0.25 + 0.04 * point.z ? after : -1.0;
}

// The share of the ray's way until it meets a surface of the picture, or below zero. A ray that was in front of the
// picture a stride ago may end up far behind a flat road, whose distance changes faster than its own.
float firstMeeting(vec3 start, vec3 end) {
    float before = 0.0, last = 1.0 / start.z;
    bool front = true;
    for (int i = 1; i <= strides; ++i) {
        float share = float(i) / float(strides);
        vec3 point = waypoint(start, end, share);
        float behind = point.z - distanceSeen(point.xy);
        bool passed = behind > 0.02 + 0.005 * point.z;
        if (passed && (front || behind < 0.3 + 1.5 * abs(point.z - last))) {
            float met = meeting(start, end, before, share);
            if (met > 0.0) return met;
        }
        before = share;
        last = point.z;
        front = !passed;
    }
    return -1.0;
}

// Light along a ray from the current surface. A rough one spreads it wider the farther it travels on the screen.
vec4 echo(vec3 ray, float roughness) {
    float ahead = smoothstep(-0.25, 0.10, dot(ray, normalize(offset)));
    if (mirrors == 0.0 || ahead == 0.0) return vec4(0.0);
    vec4 from = previousView * vec4(offset, 1.0), along = previousView * vec4(ray, 0.0);
    if (from.w < 0.1) return vec4(0.0);
    vec4 to = from + along * (along.w < 0.0 ? min(farthest, -0.8 * from.w / along.w) : farthest);
    vec3 start = vec3(from.xy / from.w, 1.0 / from.w), end = vec3(to.xy / to.w, 1.0 / to.w);
    vec2 way = end.xy - start.xy, room = (1.0 - sign(way) * start.xy) / max(abs(way), vec2(0.00001));
    float inside = clamp(min(room.x, room.y), 0.0, 1.0);
    float met = firstMeeting(start, mix(start, end, inside));
    vec2 uv = waypoint(start, mix(start, end, inside), met).xy;
    if (met < 0.0) {
        // The ray leaves for the sky or a distant shore. There its direction alone decides what it meets.
        if (inside < 1.0 || along.w <= 0.0) return vec4(0.0);
        uv = 0.5 * along.xy / along.w + 0.5;
        if (any(greaterThan(abs(uv - 0.5), vec2(0.5))) || distanceSeen(uv) < 0.5 * farthest) return vec4(0.0);
    }
    vec2 size = vec2(textureSize(echoMap, 0)), border = smoothstep(0.0, 0.12, 0.5 - abs(uv - 0.5));
    float spread = roughness * length((uv - 0.5 * start.xy - 0.5) * size);
    vec3 light = textureLod(echoMap, renderUV(uv), log2(1.0 + spread)).rgb;
    return vec4(light, ahead * border.x * border.y);
}
#else
vec4 echo(vec3 ray, float roughness) { return vec4(0.0); }
#endif

// Replace a plain mirror image wherever the last picture knows better.
vec3 withEcho(vec3 image, vec3 ray, float roughness) {
    vec4 found = echo(ray, roughness);
    return mix(image, found.rgb, found.a);
}
