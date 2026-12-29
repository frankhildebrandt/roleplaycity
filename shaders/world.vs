#version 330

in vec3 vertexPosition;
in vec3 vertexNormal;
in vec4 vertexColor;
in vec2 vertexTexCoord;
in vec2 vertexTexCoord2;
#include "frame.glsl"
#include "placement.glsl"
#include "sea_waves.glsl"
out vec3 offset;        // from origin, precise enough for derivatives far from the world centre
out vec3 normal;
out vec4 tint;
out vec2 uv;
out vec2 secondary;
flat out float lodStep;
#ifdef RPC_GPU
out vec3 former;
#else
vec3 former;
#endif

// Drops fall along a fixed column. Expand each one to a narrow triangle facing the camera.
vec3 raindrop() {
    vec3 point = vertexPosition;
    vec2 lateral = eye.xz - point.xz;
    float distanceXZ = max(length(lateral), 0.05);
    float seed = vertexTexCoord2.y;
    float height = fract(vertexTexCoord2.x - time * (0.67 + 0.18 * seed)) * 11.0;
    height += vertexTexCoord.y * (0.14 + 0.13 * seed);
    point.y += height;
    point.xz += vec2(-0.085, 0.024) * height;
    vec2 right = vec2(lateral.y, -lateral.x) / distanceXZ;
    point.xz += right * vertexTexCoord.x * (0.002 + 0.0007 * distanceXZ);
    return point - origin;
}

// Spray leaves the front of a broken wave, rises with the wind and thins out. The last value is its cover.
vec4 spray() {
    float seed = fract(0.6180 * floor(vertexTexCoord2.y)), exposure = fract(vertexTexCoord2.y);
    float offshore = -vertexTexCoord2.x;
    vec3 point = vertexPosition;
    Surf surf = shoreWave(point.xz, offshore, surfPower(seaState().x, exposure));
    float age = (surf.phase - surf.front * (0.45 + 0.5 * seed)) / (0.06 + 0.06 * seed);
    if (age <= 0.0 || age >= 1.0) return vec4(point - origin, 0.0);
    float power = surf.broken * seaState().y;
    point.y += surf.height + power * (0.15 + (0.8 + 1.8 * seed) * age * (1.0 - age) * 2.0);
    vec2 lateral = eye.xz - point.xz;
    vec2 right = vec2(lateral.y, -lateral.x) / max(length(lateral), 0.05);
    float size = 0.07 + (0.16 + 0.22 * seed) * age;
    point.xz += right * vertexTexCoord.x * size + vec2(-0.96, 0.28) * age * power;
    point.y += (vertexTexCoord.y - 0.36) * size;
    return vec4(point - origin, (0.80 - 0.60 * seed) * power * smoothstep(0.0, 0.15, age) * (1.0 - age));
}

// Rooted bending follows the same gust front as loose hair. Texture projection stays in rest space, so the former
// place of a plant differs from it only by what the wind changed.
vec2 wind(vec3 point, float seconds) {
    vec2 root = vertexTexCoord + model[3].xz + origin.xz;
    float phase = dot(root, vec2(0.044, -0.013)) + 1.49 * seconds;
    float gust = 0.65 + 0.22 * sin(phase) + 0.13 * sin(1.73 * phase - 0.8 * seconds);
    float speed = gust * (0.32 + 0.25 * weather.x + 0.43 * weather.y);
    float ripple = sin(dot(point - model[3].xyz, vec3(2.7, 1.31, 4.4)) + phase + 3.3 * seconds);
    return vertexTexCoord2.x * speed * vec2(-0.96 + 0.03 * ripple, 0.28 + 0.09 * ripple);
}

void main() {
    lodStep = surface == 0 ? model[0].w : 0.0;
    if (surface == 12) {
        float packedStep = placement[2 * gl_InstanceID + 1].x;
        if (abs(packedStep) >= 2.0) lodStep = packedStep - sign(packedStep);
    }
    vec3 point = surface == 13 ? raindrop() : placedPosition();
    former = tracking > 0.0 && surface == 0 ? vec3(formerModel * vec4(vertexPosition, 1.0)) : point;
    normal = surface == 12 ? turn(vertexNormal, placedRotation())
                           : (surface == 13 ? vertexNormal : mat3(model) * vertexNormal);
    if (surface == 0 && pass == 0 && int(vertexColor.a * 255.0 + 0.5) == 0x07) {
        float away = length(point.xz + origin.xz - eye.xz);
        point.y += seaHeight(point.xz + origin.xz, max(-vertexTexCoord.x, 0.0), vertexColor.b, away);
        // The sea follows the camera, but its waves stay in place.
        former = point;
    }
    tint = vertexColor;
    if (surface == 13 && vertexTexCoord2.y >= 2.0) {
        vec4 puff = spray();
        point = puff.xyz;
        tint.a = puff.w;
    }
    offset = point;
    uv = vertexTexCoord;
    if (surface == 0 && vertexTexCoord2.y == -4.0) {
        vec2 bend = pass == 0 ? wind(point, time) : vec2(0.0);
        if (tracking > 0.0) former.xz += wind(point, previousTime) - bend;
        point.xz += bend;
        // A plant's root is only needed for wind. Pass triangle coordinates on to the foliage mask.
        int corner = gl_VertexID % 3;
        uv = vec2(corner == 1, corner == 2);
    }
    secondary = vertexTexCoord2;
    // Painted quads are two independent triangles, BL-BR-TR and BL-TR-TL.
    int pane = int(vertexColor.a * 255.0 + 0.5) - 0x19;
    if (surface == 0 && pass == 0 && pane >= 0 && pane < 4) {
        int corner = gl_VertexID % 3;
        uv = vec2(corner > 0, corner == 2);
        if (pane >= 2) uv = vec2(corner == 1, corner > 0);
        tint.a = float(0x19 + (pane & 1)) / 255.0;
        // Both triangles start at the same lower left. Interpolate its room number and weight together.
        vec3 cornerCell = floor(vertexPosition + 0.37) + round(model[3].xyz + origin);
        float key = mod(dot(cornerCell, vec3(432, 137, 581)), 1021.0);
        secondary = corner == 0 ? vec2(key, 1.0) : vec2(0.0);
    }
    gl_Position = clipPosition(viewProjection * vec4(point, 1.0));
    gl_ClipDistance[0] = mirrorDistance(point.y + origin.y - 0.025);
}
