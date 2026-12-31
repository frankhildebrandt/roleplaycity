local Materials = require("games.linden.scenery.materials")
local shader = require("engine.client.shader")

-- The reference renderer loads the same nested world modules as the offline compiler.
for _, name in ipairs({"world.fs", "canopy.fs", "transition.fs", "pane.fs"}) do
    local source = shader(name)
    assert(not source:find("#include", 1, true) and source:find("void main", 1, true))
end

-- Lua tags the geometry and the shader picks the layer, so both lists have to agree.
local file = assert(io.open("shaders/material_list.glsl"))
local source, layers = file:read("*a"), 0
file:close()
for name, layer in source:gmatch("(%u+) = (%d+)") do
    local tag = name == "STEEL" and Materials.iron or Materials[name:lower()]
    assert(tag == (name == "STEEL" and 0x3b or 0x20 + layer) * 0x1000000, "Wrong layer for " .. name)
    layers = layers + 1
end
assert(layers == tonumber(source:match("tilesPerMetre%[(%d+)%]")), "Missing scale")

local palette = Materials.palette(Materials.brick, {wall = 0x8a4438, trims = {0x112233}})
assert(palette.wall == 0x288a4438 and palette.trims[1] == 0x28112233)
