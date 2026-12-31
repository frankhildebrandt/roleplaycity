// Layers of the generated materials. Keep them in step with games/linden/scenery/materials.lua.
const int GRASS = 0, SOIL = 1, GRAVEL = 2, SAND = 3, ROCK = 4, ASPHALT = 5, CONCRETE = 6;
const int PLASTER = 7, BRICK = 8, ROOF = 9, PLANKS = 10, BARK = 11, LEAVES = 12, NEEDLES = 13, WEAR = 14;
// Painted steel is no tag of its own. Everything tagged as iron reads this layer, see facade.glsl.
const int STEEL = 15;

// How many tiles of each one fit into a metre.
const float tilesPerMetre[16] = float[16](0.55, 0.50, 0.80, 0.33, 0.28, 0.62, 0.42,
                                          0.50, 0.50, 0.42, 0.62, 0.70, 0.45, 0.55, 0.13, 0.80);

// How deep the hollows of each one lie in metres. Zero stays flat.
const float depthOf[16] = float[16](0.0, 0.012, 0.030, 0.0, 0.040, 0.0, 0.0, 0.0,
                                    0.012, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0);
