// The layout of the grass around the camera. Keep it in step with native/graphics/lawn.hpp.
const int perRing = 150;        // blades along each side of a ring
const int perTile = 24;         // vertices of the terrain along a tile
const float spacing = 2.0;      // metres between them

// What the map of the ground from above holds besides roofs and walls, which stop all light.
const float crownCover = 0.42, openCover = 0.998, waterCover = 0.995;
