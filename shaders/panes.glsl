// A clean shop window hides nothing: only its faint mirror image covers the goods, more so at a flat angle. Outside
// it mirrors sky and street, inside the walls of the lit room. Alpha is the share of the mirror image.
vec4 clearPane(vec3 n, vec3 v, float dist) {
    vec3 ray = reflect(-v, n);
    float open = surroundings(n).x;
    vec3 image = mix(ambientLight(ray, 0.0), opposite(skyColor(ray), ray, 0.8), open);
    image += lampLight(vec3(0.5 * (1.0 - open)), n, v, vec3(0.0), 1.0, 0.9);
    image = withEcho(image, ray, 0.03) + sunLight * sunlight(n) * highlight(n, v, sun, 0.95) * 0.5;
    float share = min(1.6 * fresnel(dot(n, v)), 0.6) * (1.0 - luma(hazeAt(dist)));
    return vec4(exposed(image * linear(tint.rgb)), share);
}
