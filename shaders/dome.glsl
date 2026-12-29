// A flat picture of the upper half of the sky. Every patch gets as many pixels as it takes room in the sky.
vec2 domePlace(vec3 ray) {
    float level = length(ray.xz);
    vec2 way = level > 0.0 ? ray.xz / level : vec2(0.0);
    return 0.5 + 0.5 * way * sqrt(1.0 - clamp(ray.y, 0.0, 1.0));
}

// The direction that ends at this place, or straight down outside of the circle.
vec3 domeRay(vec2 place) {
    vec2 way = 2.0 * place - 1.0;
    float square = dot(way, way), height = 1.0 - square;
    if (square >= 1.0) return vec3(0.0, -1.0, 0.0);
    return vec3(way * sqrt(2.0 - square), height).xzy;
}
