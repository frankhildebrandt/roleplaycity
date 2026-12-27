#version 330

in vec3 offset;
in vec4 tint;
uniform int surface;
out vec2 cover;
#include "material_list.glsl"

// Height above the block and how much light it stops. Crowns let a good part through.
void main() {
    int layer = int(tint.a * 255.0 + 0.5) - 0x20;
    bool leaf = surface == 0 && (layer == LEAVES || layer == NEEDLES);
    cover = vec2(offset.y, leaf ? 0.42 : 1.0);
}
