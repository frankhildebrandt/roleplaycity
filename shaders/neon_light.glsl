// Light of glowing tubes and letters in its own colours, on finer layers above those of the windows. They start a
// little above the corner of the block, because streets run there. Keep in step with native/gpu/window_light.hpp.
const float neonVoxel = 0.75, neonLayers = 24.0, neonFloor = 4.5;

// The middle of a layer in metres above the block.
vec4 neonHeight(vec4 layer) {
    return neonFloor + (layer + 0.5) * neonVoxel;
}
