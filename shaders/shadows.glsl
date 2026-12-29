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

// Share of the sun that reaches a point below the clouds. Use the finest layer and blend into the next at its border.
// Moving the lookup along the normal keeps lit slopes free of their own shadow.
float sunlight(vec3 n) {
    float light = 0.0, open = 1.0;
    for (int i = 0; i < 3 && open > 0.004; ++i) {
        vec4 scale = cascade[i];
        if (scale.w == 0.0) continue;
        vec3 q = (shadowMatrix[i] * vec4(offset + n * scale.x * 1.5, 1.0)).xyz;
        vec2 border = abs(q.xy - 0.5);
        float edge = max(border.x, border.y);
        if (edge > 0.495) continue;
        q.z -= scale.x * 0.7 / scale.z;
        float share = open * (1.0 - smoothstep(0.42, 0.49, edge));
        light += share * tent(q, float(i), scale.y);
        open -= share;
    }
    return (light + open) * cloudLight();
}
