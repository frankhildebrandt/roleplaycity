local Materials = require("games.linden.scenery.materials")

-- Lua tags the geometry and the shader picks the layer, so both lists have to agree.
local file = assert(io.open("shaders/material_list.glsl"))
local source, layers = file:read("*a"), 0
file:close()
for name, layer in source:gmatch("(%u+) = (%d+)") do
    assert(Materials[name:lower()] == (0x20 + layer) * 0x1000000, "Wrong layer for " .. name)
    layers = layers + 1
end
assert(layers == tonumber(source:match("tilesPerMetre%[(%d+)%]")), "Missing scale")

local palette = Materials.palette(Materials.brick, {wall = 0x8a4438, trims = {0x112233}})
assert(palette.wall == 0x288a4438 and palette.trims[1] == 0x28112233)
