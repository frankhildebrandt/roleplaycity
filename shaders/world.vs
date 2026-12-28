#version 330

in vec3 vertexPosition;
in vec3 vertexNormal;
in vec4 vertexColor;
in vec2 vertexTexCoord;
in vec2 vertexTexCoord2;
#include "frame.glsl"
#include "projection.glsl"
uniform mat4 model;             // to positions relative to origin
uniform vec4 placement[128];    // position and scale, then rotation (x, y, z, w)
uniform int surface;            // 0 painted geometry, 12 textured objects, 13 rain
out vec3 offset;        // from origin, precise enough for derivatives far from the world centre
out vec3 normal;
out vec4 tint;
out vec2 uv;
out vec2 secondary;
out vec3 screen;

#include "light.glsl"
#include "daylight.glsl"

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

vec3 turn(vec3 point, vec4 q) {
    return point + 2.0 * cross(q.xyz, cross(q.xyz, point) + q.w * point);
}

// Rooted bending follows the same gust front as loose hair. Texture projection stays in rest space.
vec2 wind(vec3 point) {
    vec2 root = vertexTexCoord + model[3].xz + origin.xz;
    float phase = dot(root, vec2(0.044, -0.013)) + 1.49 * time;
    float gust = 0.65 + 0.22 * sin(phase) + 0.13 * sin(1.73 * phase - 0.8 * time);
    float speed = gust * (0.32 + 0.25 * weather.x + 0.43 * weather.y);
    float ripple = sin(dot(point - model[3].xyz, vec3(2.7, 1.31, 4.4)) + phase + 3.3 * time);
    return vertexTexCoord2.x * speed * vec2(-0.96 + 0.03 * ripple, 0.28 + 0.09 * ripple);
}

void main() {
    vec3 point;
    if (surface == 12) {
        vec4 place = placement[2 * gl_InstanceID];
        vec4 rotation = placement[2 * gl_InstanceID + 1];
        point = place.xyz - origin + turn(vertexPosition, rotation) * place.w;
        normal = turn(vertexNormal, rotation);
    } else if (surface == 13) {
        point = raindrop();
        normal = vertexNormal;
    } else {
        point = vec3(model * vec4(vertexPosition, 1.0));
        normal = mat3(model) * vertexNormal;
    }
    offset = point;
    uv = vertexTexCoord;
    if (surface == 0 && vertexTexCoord2.y == -4.0) {
        if (pass == 0) point.xz += wind(point);
        // A plant's root is only needed for wind. Pass triangle coordinates on to the foliage mask.
        int corner = gl_VertexID % 3;
        uv = vec2(corner == 1, corner == 2);
    }
    secondary = vertexTexCoord2;
    tint = vertexColor;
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
    screen = gl_Position.xyw;
    setDaylight();
}
