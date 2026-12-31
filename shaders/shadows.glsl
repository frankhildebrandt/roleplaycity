uniform sampler2DArrayShadow shadowMap;
uniform sampler2DArray shadowDepth;
#include "clouds.glsl"

// Nine bilinear comparisons add up to a smooth 5x5 tent without noise or visible texels.
float tent(vec3 q, float layer, float texel) {
    q.xy = renderUV(q.xy);
    vec2 grid = floor(q.xy / texel + 0.5);
    vec2 s = q.xy / texel + 0.5 - grid;
    vec2 corner = (grid - 0.5) * texel;
    vec3 wx = vec3(4.0 - 3.0 * s.x, 7.0, 1.0 + 3.0 * s.x);
    vec3 wy = vec3(4.0 - 3.0 * s.y, 7.0, 1.0 + 3.0 * s.y);
    vec3 x = vec3((3.0 - 2.0 * s.x) / wx.x - 2.0, (3.0 + s.x) / wx.y, s.x / wx.z + 2.0) * texel + corner.x;
    vec3 y = vec3((3.0 - 2.0 * s.y) / wy.x - 2.0, (3.0 + s.y) / wy.y, s.y / wy.z + 2.0) * texel + corner.y;
    float sum = 0.0;
    for (int j = 0; j < 3; ++j) {
        vec3 row = vec3(texture(shadowMap, vec4(x.x, y[j], layer, q.z)),
                        texture(shadowMap, vec4(x.y, y[j], layer, q.z)),
                        texture(shadowMap, vec4(x.z, y[j], layer, q.z)));
        sum += wy[j] * dot(row, wx);
    }
    return sum / 144.0;
}

// Places on a disc where the search looks for casters.
const vec2 looks[12] = vec2[12](
    vec2(0.16, 0.10), vec2(-0.21, 0.25), vec2(-0.12, -0.37), vec2(0.46, -0.12), vec2(0.27, 0.53), vec2(-0.59, -0.12),
    vec2(-0.45, 0.60), vec2(0.36, -0.66), vec2(0.80, 0.21), vec2(-0.51, -0.69), vec2(0.05, 0.93), vec2(0.78, -0.57));

// The widest soft edge that a layer draws, in texels. Wider ones come from the next coarser layer.
const float widest = 16.0;

// The place in a layer, moved along the normal, and in w the share of this layer in the result.
vec4 inLayer(int i, vec3 n) {
    if (cascade[i].w == 0.0) return vec4(0.0);
    vec3 q = (shadowMatrix[i] * vec4(offset + n * cascade[i].x * 1.5, 1.0)).xyz;
    q.z -= cascade[i].x * 0.7 / cascade[i].z;
    vec2 border = abs(q.xy - 0.5);
    return vec4(q, 1.0 - smoothstep(0.42, 0.49, max(border.x, border.y)));
}

// Return the width of the soft edge in metres and how surely there is one. A caster counts once the disc of the sun
// reaches past it. The ground itself never does, as it would have to rise almost straight towards the sun. The search
// takes the two finest layers at hand. It ends after the first if casters block every look and none is far enough for
// an edge as wide as the search.
vec2 softEdge(vec4 at[3]) {
    float wide = penumbra * (1.0 + 1.5 * max(weather.z, 0.5 * weather.x));
    float found = 0.0, nearness = 0.0;
    int first = at[0].w > 0.0 ? 0 : 1, blocked = 0;
    for (int i = first; i < min(first + 2, 3) && blocked < 12; ++i) {
        if (at[i].w == 0.0) continue;
        blocked = 0;
        for (int j = 0; j < 12; ++j) {
            vec2 look = 0.5 * widest * looks[j];
            float depth = textureLod(shadowDepth, vec3(renderUV(at[i].xy + look * cascade[i].y), float(i)), 0.0).r;
            float away = (at[i].z - depth) * cascade[i].z;
            float counts = clamp(0.5 * wide * away / (length(look) * cascade[i].x) - 1.0, 0.0, 1.0);
            found += counts;
            nearness += counts / max(away, 0.01);
            if (away > 0.0 && wide * away < 0.5 * widest * cascade[i].x) ++blocked;
        }
    }
    return found == 0.0 ? vec2(0.0) : vec2(wide * found / nearness, min(2.0 * found, 1.0));
}

// The share of the sun that a caster leaves free, for a soft edge of this many texels. The comparisons stand close
// enough to blend into each other without noise. Like on a chessboard, the black squares come first. The white ones
// follow only where the black ones disagree.
float soften(vec3 q, float layer, float texel, float width) {
    int side = int(clamp(ceil(0.5 * width), 3.0, 0.5 * widest));
    float sum = 0.0, total = 0.0;
    for (int white = 0; white < 2; ++white) {
        for (int j = 0; j < side; ++j) {
            for (int i = (j + white) % 2; i < side; i += 2) {
                vec2 at = (vec2(i, j) + 0.5) / float(side) * 2.0 - 1.0;
                vec2 weight = 1.0 - at * at;
                float share = weight.x * weight.y;
                sum += share * texture(shadowMap, vec4(renderUV(q.xy + 0.5 * width * texel * at), layer, q.z));
                total += share;
            }
        }
        if (sum == 0.0 || sum == total) break;
    }
    return sum / total;
}

// Share of the sun that reaches a point below the clouds. Use the finest layer and blend into the next at its border
// and where the soft edge of a far caster gets too wide for it. Moving the lookup along the normal keeps lit slopes
// free of their own shadow. Faces that look away from the sun get none of its light, so they do without soft edges, and
// so does everything below a closed cover, where hardly any of it is left.
float sunlight(vec3 n) {
    vec4 at[3] = vec4[3](inLayer(0, n), inLayer(1, n), inLayer(2, n));
    vec2 edge = penumbra > 0.0 && weather.x < 0.99 && dot(n, sun) > -0.35 ? softEdge(at) : vec2(0.0);
    float light = 0.0, open = 1.0;
    for (int i = 0; i < 3 && open > 0.004; ++i) {
        float width = edge.x / max(cascade[i].x, 0.0001);
        float share = open * at[i].w;
        if (i < 2 && at[i + 1].w > 0.0) share *= 1.0 - smoothstep(0.75 * widest, widest, width);
        if (share == 0.0) continue;
        float soft = edge.y * smoothstep(5.0, 8.0, width);
        float hit = soft < 1.0 ? tent(at[i].xyz, float(i), cascade[i].y) : 0.0;
        if (soft > 0.0) hit = mix(hit, soften(at[i].xyz, float(i), cascade[i].y, min(width, widest)), soft);
        light += share * hit;
        open -= share;
    }
    return (light + open) * cloudLight();
}
