// The heights in the block of air around the player. Keep in step with native/graphics/skylight.hpp.
// Rooms and canopies need fine layers. Above them, coarse ones reach the roofs of towers.
const float voxel = 1.5, span = 144.0, coarse = 6.0;
const float fineLayers = 20.0, layers = 36.0;

// The middle of a layer in metres above the block.
vec4 heightOf(vec4 layer) {
    return (min(layer, fineLayers) + 0.5) * voxel + step(fineLayers, layer) * ((layer - fineLayers + 0.5) * coarse - 0.5 * voxel);
}

// The layer at a height, with whole numbers on the borders between layers.
float layerAt(float height) {
    float fine = (fineLayers - 0.5) * voxel, gap = 0.5 * (voxel + coarse);
    return min(height, fine) / voxel + clamp((height - fine) / gap, 0.0, 1.0) + max(height - fine - gap, 0.0) / coarse;
}
