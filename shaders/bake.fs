#version 330

// Bakes one material into its layer of the two texture arrays. Runs once, see native/graphics/materials.cpp.
layout(location = 0) out vec4 colorMap;     // colour, height
layout(location = 1) out vec4 reliefMap;    // slope, roughness, light that reaches the hollows
uniform int layer;
uniform float side;

// Colours are display values. The depth of the relief counts in widths of the tile.
struct Sample {
    vec3 color;
    float height, roughness, open, depth;
};

#include "patterns.glsl"
#include "recipes_ground.glsl"
#include "recipes_street.glsl"
#include "recipes_walls.glsl"
#include "recipes_plants.glsl"
#include "material_list.glsl"

Sample recipe(vec2 uv) {
    switch (layer) {
    case GRASS: return grass(uv);
    case SOIL: return soil(uv);
    case GRAVEL: return gravel(uv);
    case SAND: return sand(uv);
    case ROCK: return rock(uv);
    case ASPHALT: return asphalt(uv);
    case WEAR: return damage(uv);
    case STEEL: return steel(uv);
    case CONCRETE: return concrete(uv);
    case BRICK: return brick(uv);
    case ROOF: return roof(uv);
    case PLANKS: return planks(uv);
    case BARK: return bark(uv);
    case LEAVES: return leaves(uv);
    case NEEDLES: return needles(uv);
    }
    return plaster(uv);
}

// How far the surface falls from one neighbouring texel to the other.
float fall(vec2 uv, vec2 texel) {
    return recipe(uv - texel).height - recipe(uv + texel).height;
}

// SDL always encodes RGB on an sRGB attachment. Preserve the recipe's display values and linear height.
vec3 bakeColor(vec3 color) {
#ifdef RPC_GPU
    return mix(pow((color + 0.055) / 1.055, vec3(2.4)), color / 12.92, lessThanEqual(color, vec3(0.04045)));
#else
    return color;
#endif
}

void main() {
    vec2 uv = gl_FragCoord.xy / side;
    Sample here = recipe(uv);
    vec2 slope = vec2(fall(uv, vec2(1.0 / side, 0.0)), fall(uv, vec2(0.0, 1.0 / side))) * here.depth * side * 0.5;
    colorMap = vec4(bakeColor(clamp(here.color, 0.0, 1.0)), clamp(here.height, 0.0, 1.0));
    reliefMap = clamp(vec4(0.5 + 0.5 * slope, here.roughness, here.open), 0.0, 1.0);
}
