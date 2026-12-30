#version 330

in vec2 spot;
flat in vec2 way;
flat in float radius;
flat in vec2 strength;
flat in float fresh;
out vec4 finalColor;        // which way plants give, how much of it is due to somebody who is there, how flat they lie

// Plants below the middle follow the movement, the ones beside it lean outwards.
void main() {
    float size = dot(way, way), t = size > 0.0 ? clamp(dot(spot, way) / size, 0.0, 1.0) : 0.0;
    vec2 off = spot - t * way;
    float away = length(off) / radius;
    vec2 along = way / max(sqrt(size), 0.05), outward = off / max(length(off), 0.001);
    vec2 aside = mix(along, outward, smoothstep(0.0, 0.7, away)) * strength.x * (1.0 - smoothstep(0.5, 1.0, away));
    float here = fresh * (1.0 - smoothstep(0.7, 1.0, away));
    finalColor = vec4(aside, here, strength.y * (1.0 - smoothstep(0.6, 1.0, away)));
}
