// The halls of the nightclubs: entrance and depth in metres and the share of the night sky's light. They reach
// seven metres to both sides. tests/klint_club_halls.lua compares them with games/linden/klint/clubs/sites.lua.
const vec4 halls[3] = vec4[3](
    vec4(-226.0, 11869.0, 29.7, 0.15),
    vec4(292.0, 11965.0, 22.7, 1.0),
    vec4(428.5, 12349.0, 22.7, 1.0));

// Noon stays outside. Behind the first three metres a hall gets no more light from the sky than at night, Ruby Rooms even less.
void dimHalls() {
    if (position.y > 3.9 || position.y < -0.5) return;
    float dark = 0.0, share = 1.0;
    for (int i = 0; i < 3; ++i) {
        float depth = halls[i].y - position.z;
        if (abs(position.x - halls[i].x) < 7.1 && depth < halls[i].z) {
            dark = max(dark, clamp(depth / 3.0, 0.0, 1.0));
            share = halls[i].w;
        }
    }
    vec3 night = share * vec3(0.07, 0.09, 0.14), flash = flashLight();
    domeLight = mix(domeLight, min(domeLight - flash, night) + flash, dark);
    airLight = mix(airLight, min(airLight, night), dark);
    zenithLight = mix(zenithLight, min(zenithLight, night), dark);
    sunLight *= 1.0 - dark;
}
