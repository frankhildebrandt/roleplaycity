// Water that a fountain throws. Each triangle follows its own ballistic path again and again, so a mesh that never
// changes keeps moving. The normal holds the speed at the nozzle, the second coordinates the phase and the negative
// flight time. Colours hold size, spread, one for a ring wave instead of a drop, and cover. A quarter in between stands
// for water that needs rain. See Geometry::drop.
#include "streak.glsl"

float dice(float seed) {
    return fract(sin(seed) * 4375.85);
}

// Pumps never run evenly. All drops that left the nozzle together share the same push.
float pumped(float seconds, float place) {
    return 1.0 + 0.017 * sin(5.3 * seconds + place) + 0.011 * sin(13.1 * seconds + 2.7 * place);
}

// A ring on the water that opens up, as a triangle around its circle.
vec4 ripple(vec2 corner, float age, inout vec2 inside) {
    vec3 point = vertexPosition - origin + flatDisc(corner, 2.0 * vertexColor.r * (0.12 + 0.88 * age), inside);
    return vec4(point, vertexColor.a * smoothstep(0.0, 0.1, age) * (1.0 - age) * (1.0 - age));
}

// Return the place of a corner and the cover of the whole drop.
vec4 drop(vec2 corner, inout vec2 inside) {
    float life = -vertexTexCoord2.y, turn = vertexTexCoord2.x + time / life;
    float age = fract(turn), number = 127.1 * vertexTexCoord2.x + mod(floor(turn), 61.0);
    if (vertexColor.b > 0.5) return ripple(corner, age, inside);
    float flight = age * life;
    vec3 push = vec3(dice(number), dice(number + 1.7), dice(number + 3.1)) - 0.5;
    vec3 speed = vertexNormal * pumped(time - flight, dot(vertexPosition.xz, vec2(2.3, 3.7)));
    speed += push * 2.0 * vertexColor.g * length(vertexNormal);
    vec3 point = vertexPosition - origin + speed * flight;
    point.y -= 0.5 * GRAVITY * flight * flight;
    point.xz += downwind * (0.22 * breeze() * flight * flight);
    speed.y -= GRAVITY * flight;

    float size = 0.1 * vertexColor.r * (0.5 + 1.0 * dice(number + 5.3)) * (1.0 - 0.45 * smoothstep(0.15, 0.6, age));
    float share = streak(corner, speed, size, point);
    return vec4(point, vertexColor.a * share * smoothstep(0.0, 0.03, age) * smoothstep(1.0, 0.94, age));
}

// Water from a pipe stops with the rain, drop by drop.
float fed() {
    if (vertexColor.b < 0.1 || vertexColor.b > 0.9) return 1.0;
    visitWeather(vertexPosition.xz);
    return step(dice(vertexTexCoord2.x * 91.7), pouring());
}
