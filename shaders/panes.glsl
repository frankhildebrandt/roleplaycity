// What a pane mirrors from outside the picture: sky and street, inside the walls of the lit room.
vec3 paneImage(vec3 ray, float open) {
    return mix(ambientLight(ray, 0.0), opposite(skyColor(ray), ray, 0.8), open);
}

// The coat on the street side of building glass has the tint of Materials.glazing, see games/linden/scenery/glazing.lua.
// It shows by day only, so lit rooms stay bright at night.
bool isCoat() {
    return ivec3(round(tint.rgb * 255.0)) == ivec3(0xb6, 0xc9, 0xbf);
}

// A clean shop window hides little: only its mirror image covers the goods, more so at a flat angle. Outside it mirrors
// sky and street, inside the walls of the lit room. A tint below white swallows some of the light from behind, as in
// cars. A coat mirrors more, in its own colour and in slightly uneven glass. Alpha is the share that no longer comes
// through.
vec4 clearPane(vec3 n, vec3 v, float dist) {
    float coat = isCoat() ? smoothstep(-0.12, 0.10, skySun.y) : 0.0, open = surroundings(n).x;
    vec3 through = isCoat() ? mix(vec3(1.0), linear(tint.rgb), coat) : linear(tint.rgb);
    vec3 ray = reflect(-v, normalize(mix(n, paneNormal(n, vec2(0.0)), coat)));
    vec3 image = paneImage(ray, open);
    image += lampLight(vec3(0.5 * (1.0 - open)), n, v, vec3(0.0), 1.0, 0.9);
    image = withEcho(image, ray, 0.03) * mix(vec3(1.0), through / through.g, coat);
    image += sunLight * sunlight(n) * highlight(n, v, sun, 0.95) * 0.5;
    float clear = 1.0 - luma(hazeAt(dist)), edge = fresnel(dot(n, v));
    float share = min(mix(1.6 * edge, 0.18 + 0.82 * edge, coat), 0.6) * clear;
    float cover = 1.0 - (1.0 - share) * mix(1.0, luma(through), clear);
    return vec4(exposed(image * share / cover), cover);
}
