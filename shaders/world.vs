#version 330

in vec3 vertexPosition;
in vec3 vertexNormal;
in vec4 vertexColor;
in vec2 vertexTexCoord;
in vec2 vertexTexCoord2;
#include "frame.glsl"
#include "placement.glsl"
#include "sea_waves.glsl"
#include "wind.glsl"
#include "cloth.glsl"
#include "fire_uv.glsl"
#include "cards.glsl"
#include "material_list.glsl"
#include "joints.glsl"
#include "casing.glsl"
out vec3 offset;        // from origin, precise enough for derivatives far from the world centre
out vec3 normal;
out vec4 tint;
out vec2 uv;
out vec2 secondary;
flat out float lodStep;
out vec3 rest;          // in the frame of the mesh
flat out vec3 weathered; // how wet and dirty a vehicle is and how fast it moves
#ifdef RPC_GPU
out vec3 former;
#include "stamp_map.glsl"
#include "trodden.glsl"
#else
vec3 former;
#endif

#include "snowfall.glsl"

// Drops fall along a fixed column, which the gusts of a thunderstorm tilt and stretch. Expand each one to a narrow triangle facing
// the camera.
vec3 raindrop() {
    vec3 point = vertexPosition;
    vec2 lateral = eye.xz - point.xz;
    float distanceXZ = max(length(lateral), 0.05);
    float seed = vertexTexCoord2.y;
    float height = fract(vertexTexCoord2.x - time * (0.67 + 0.18 * seed)) * 11.0;
    height += vertexTexCoord.y * (0.14 + 0.13 * seed) * (1.0 + 1.1 * storm.w);
    point.y += height;
    float tilt = 0.0885 + 0.30 * storm.w * gust(gustPhase(point.xz, time), time);
    point.xz += tilt * downwind * height;
    vec2 right = vec2(lateral.y, -lateral.x) / distanceXZ;
    point.xz += right * vertexTexCoord.x * (0.002 + 0.0007 * distanceXZ) * (1.0 + 0.6 * storm.w);
    return point - origin;
}

// Spray leaves the front of a broken wave, rises with the wind and thins out. The last value is its cover.
vec4 spray() {
    float seed = fract(0.6180 * floor(vertexTexCoord2.y)), exposure = fract(vertexTexCoord2.y);
    float offshore = -vertexTexCoord2.x;
    vec3 point = vertexPosition;
    vec2 state = seaState(weatherAtSea(point.xz));
    Surf surf = shoreWave(point.xz, offshore, surfPower(state.x, exposure));
    float age = (surf.phase - surf.front * (0.45 + 0.5 * seed)) / (0.06 + 0.06 * seed);
    if (age <= 0.0 || age >= 1.0) return vec4(point - origin, 0.0);
    float power = surf.broken * state.y;
    point.y += surf.height + power * (0.15 + (0.8 + 1.8 * seed) * age * (1.0 - age) * 2.0);
    vec2 lateral = eye.xz - point.xz;
    vec2 right = vec2(lateral.y, -lateral.x) / max(length(lateral), 0.05);
    float size = 0.07 + (0.16 + 0.22 * seed) * age;
    point.xz += right * vertexTexCoord.x * size + downwind * age * power;
    point.y += (vertexTexCoord.y - 0.36) * size;
    return vec4(point - origin, (0.80 - 0.60 * seed) * power * smoothstep(0.0, 0.15, age) * (1.0 - age));
}

#include "pouring.glsl"
#include "drops.glsl"
#include "drift.glsl"

// Rooted bending follows the same gust front as loose hair. Texture projection stays in rest space, so the former
// place of a plant differs from it only by what the wind changed.
vec2 wind(vec3 point, float seconds) {
    vec2 root = vertexTexCoord + model[3].xz + origin.xz;
    float phase = gustPhase(root, seconds);
    float speed = gust(phase, seconds) * breeze();
    float ripple = sin(dot(point - model[3].xyz, vec3(2.7, 1.31, 4.4)) + phase + 3.3 * seconds);
    return vertexTexCoord2.x * speed * (downwind + vec2(0.03, 0.09) * ripple);
}

bool isFoliage(vec2 mark) {
    return mark.y <= -4.0 && mark.y > -5.0;
}

// The stems keep the colour of their bark.
bool isLeaf(float tag) {
    return abs(tag * 255.0 - float(0x20 + LEAVES) - 0.5) < 1.0;
}

#ifdef RPC_GPU
// Low plants carry their height above the root, see foliageMark() in native/graphics/plants.cpp. They bend away from
// whoever brushes past, and feet and wheels crush what grows right below them.
vec3 giving(vec4 tread) {
    float rise = (-4.0 - vertexTexCoord2.y) / 0.3;
    float crushed = tread.w * (1.0 - smoothstep(0.35, 0.8, rise));
    vec2 aside = tread.xy * max(tread.z * min(0.6 * rise, 0.3), crushed * 0.5 * rise);
    return vec3(aside.x, -0.9 * crushed * rise - 0.3 * length(aside), aside.y);
}
#endif

void main() {
    lodStep = surface == 0 ? model[0].w : 0.0;
    if (surface == 12) {
        float packedStep = placement[2 * gl_InstanceID + 1].x;
        if (abs(packedStep) >= 2.0) lodStep = packedStep - sign(packedStep);
    }
    rest = vertexPosition;
    weathered = surface == 0 ? vec3(model[1].w, model[2].w, model[3].w) : vec3(0.0);
    bool drifting = surface == 13 && vertexTexCoord2.y >= 0.0 && vertexTexCoord2.y < 2.0 && flaky(vertexTexCoord2.y);
    vec2 corner = vertexTexCoord;
    vec3 point = drifting ? flake(corner) : surface == 13 ? raindrop() : placedPosition();
    former = tracking > 0.0 && surface == 0 ? vec3(formerModel * vec4(vertexPosition, 1.0)) : point;
    normal = surface == 12 ? turn(vertexNormal, placedRotation())
                           : (surface == 13 ? vertexNormal : mat3(model) * vertexNormal);
    if (surface == 0 && pass == 0 && int(vertexColor.a * 255.0 + 0.5) == 0x07) {
        float away = length(point.xz + origin.xz - eye.xz);
        point.y += seaHeight(point.xz + origin.xz, max(-vertexTexCoord.x, 0.0), vertexColor.b, away);
        // The sea follows the camera, but its waves stay in place.
        former = point;
    }
    Card card;
    bool pictured = surface == 0 && int(vertexColor.a * 255.0 + 0.5) == CARD;
    if (pictured) {
        card = cardFacing(point, vertexNormal, vertexTexCoord.y, eye - origin - point);
        former = point = cardCorner(card, vertexTexCoord);
        normal = card.view;
    }
    tint = vertexColor;
    uv = corner;
    secondary = vertexTexCoord2;
    if (pictured) secondary = vec2(card.height, 0.0);
#ifdef RPC_GPU
    if (pictured) tint.rgb = foliageTone(vertexPosition.xz + model[3].xz + origin.xz);
#endif
    if (surface == 13 && vertexTexCoord2.y <= -100.0) {
        point = drift(vertexTexCoord, normal, secondary.x);
    } else if (surface == 13 && vertexTexCoord2.y <= -50.0) {
        point = vertexPosition - origin;
    } else if (surface == 13 && (vertexTexCoord2.y >= 2.0 || vertexTexCoord2.y < 0.0)) {
        vec4 moved = vertexTexCoord2.y < 0.0 ? drop(vertexTexCoord, uv) : spray();
        point = moved.xyz;
        tint.a = moved.w;
        if (vertexTexCoord2.y < 0.0) tint.a *= fed();
    } else if (surface != 13 && pass == 0 && isCloth(vertexTexCoord2)) {
        Sway sway = placedSway(point, time);
        former += (tracking > 0.0 ? placedSway(point, previousTime).shift : sway.shift);
        point += sway.shift;
        normal = leaned(normal, sway);
        secondary = vec2(0.0);
    }
    if (surface == 0 && isJoint(vertexTexCoord2)) {
        vec3 fromEye = point - (eye - origin);
        uv.x *= jointReach(vertexTexCoord2.x, fromEye);
        // A step toward the eye keeps its place on the screen and lifts it off the floor.
        vec3 moved = normal * uv.x - 0.003 * fromEye;
        point += moved;
        former += moved;
    }
    offset = point;
    if (surface == 0 && isFoliage(vertexTexCoord2)) {
        vec2 bend = pass == 0 ? wind(point, time) : vec2(0.0);
        if (tracking > 0.0) former.xz += wind(point, previousTime) - bend;
        point.xz += bend;
#ifdef RPC_GPU
        if (pass == 0 && vertexTexCoord2.y < -4.0) {
            vec2 place = offset.xz + origin.xz;
            vec3 pushed = giving(treadAt(trodden[0], place));
            if (tracking > 0.0) former += giving(treadAt(trodden[1], place)) - pushed;
            point += pushed;
        }
#endif
        // A plant's root is only needed for wind. Pass triangle coordinates on to the foliage mask.
        int corner = gl_VertexID % 3;
        uv = vec2(corner == 1, corner == 2);
        if (isLeaf(vertexColor.a)) tint.rgb *= foliageTone(vertexTexCoord + model[3].xz + origin.xz);
    }
    if (surface == 12 && hearthUV(uv)) {
        vec4 place = placement[2 * gl_InstanceID];
        secondary.x = fract(dot(place.xz, vec2(.173, .317))) * 17.0;
        if (uv.x > -49.0) {
            float tip = uv.y + 64.0;
            float phase = (uv.x + 48.0) * 43.0 + secondary.x;
            float wave = time * 8.7 + phase;
            point.xz += place.w * tip * (.076 * vec2(sin(wave-tip*4.1), cos(wave*.79-tip*4.8))
                       + .045 * tip * downwind);
            point.y += place.w * tip * (.079*sin(wave) + .048*sin(wave*1.72));
        }
    }
    // Painted quads are two independent triangles, BL-BR-TR and BL-TR-TL.
    int tag = int(vertexColor.a * 255.0 + 0.5);
    bool framed = tag >= 0x0a && tag < 0x0e;
    int pane = tag - (framed ? 0x0a : 0x19);
    if (surface == 0 && pass == 0 && pane >= 0 && pane < 4) {
        int corner = gl_VertexID % 3;
        uv = vec2(corner > 0, corner == 2);
        if (pane >= 2) uv = vec2(corner == 1, corner > 0);
        tint.a = float(tag - (pane & 2)) / 255.0;
        // Both triangles start at the same lower left. Interpolate its room number and weight together.
        vec3 start = vertexPosition + (framed ? casing : 0.0) * vec3(vertexNormal.z, 1.0, -vertexNormal.x);
        vec3 cornerCell = floor(start + 0.37) + round(model[3].xyz + origin);
        float key = mod(dot(cornerCell, vec3(432, 137, 581)), 1021.0);
        secondary = corner == 0 ? vec2(key, 1.0) : vec2(0.0);
    }
    gl_Position = clipPosition(viewProjection * vec4(point, 1.0));
    gl_ClipDistance[0] = mirrorDistance(point);
}
