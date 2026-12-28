uniform vec4 body;              // roughness, metal, depth of the normal map, strength of the occlusion
uniform sampler2D normalMap;
uniform sampler2D finishMap;    // occlusion, roughness, metal, packed as in glTF

// Derive both axes of the texture from neighbouring pixels, so no mesh has to store tangents.
// Their sign follows the direction in which the render target counts its rows. Green points up the image.
vec3 mapped(vec3 n) {
    vec2 uvX = dFdx(uv), uvY = dFdy(uv);
    vec3 sideX = cross(stepY, n), sideY = cross(n, stepX);
    vec3 right = sideX * uvX.x + sideY * uvY.x, down = sideX * uvX.y + sideY * uvY.y;
    float size = max(dot(right, right), dot(down, down));
    if (size <= 0.0) return n;
    vec3 texel = texture(normalMap, uv).xyz * 2.0 - 1.004;
    vec2 slope = texel.xy * body.z * sign(dot(cross(stepX, stepY), n)) * inversesqrt(size);
    return normalize(right * slope.x - down * slope.y + n * texel.z);
}

// Imported objects are matte unless their material says otherwise. White maps keep its factors.
void crafted(inout Finish finish, out float metal) {
    vec3 share = texture(finishMap, uv).rgb;
    metal = body.y * share.b;
    finish.gloss = 1.0 - body.x * share.g;
    finish.open = mix(1.0, share.r, body.w);
    if (body.z > 0.0) finish.normal = mapped(finish.normal);
}
