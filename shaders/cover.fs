#version 330

in vec3 offset;
in vec4 tint;
in vec2 uv;
uniform int surface;
out vec2 cover;
#include "material_list.glsl"
#include "lawn.glsl"

// Height above the block and how much light it stops. Crowns let a good part through. Open terrain beyond the shoulder
// of a road is marked for the grass and water for the drops that fall from roofs.
void main() {
    int layer = int(tint.a * 255.0 + 0.5) - 0x20;
    bool leaf = surface == 0 && (layer == LEAVES || layer == NEEDLES);
    bool open = surface == 0 && layer == 0x10 - 0x20 && uv.x > 1.2;
    bool wet = surface == 0 && layer == 0x03 - 0x20;
    cover = vec2(offset.y, leaf ? crownCover : open ? openCover : wet ? waterCover : 1.0);
}
