local Materials = require("games.linden.scenery.materials")
local Turned = require("games.linden.scenery.planter.turned")
local Pot = {}
local clay, damp, lime = Materials.concrete + 0xb56548, Materials.concrete + 0xa35a41, Materials.concrete + 0xbe7b5f
local lip, soil = Materials.concrete + 0xc97a54, Materials.soil + 0x5a422f

-- Radius and height in pot radii. Water darkens the foot and leaves lime on the chamfer above it.
-- The rolled rim starts inside the body, so their different side counts leave no gap, and ends at the earth.
local foot, step, shoulder = {0.69, 0}, {0.69, 0.10}, {0.655, 0.135}
local top = {0.975, 1.28}
local rim = {{0.94, 1.24}, {1.07, 1.32}, {1.07, 1.42}, {1.0, 1.505}, {0.90, 1.45}}

-- A turned terracotta pot. Its foot stands exactly on y and fills the collision footprint.
function Pot.near(g, x, y, z, r)
    local start = Turned.start(g)
    Turned.band(g, x,y,z, r, foot, step, 16, damp)
    Turned.band(g, x,y,z, r, step, shoulder, 16, lime)
    Turned.band(g, x,y,z, r, shoulder, top, 16, clay)
    for i = 2, #rim do Turned.band(g, x,y,z, r, rim[i-1], rim[i], 18, lip) end
    Turned.mound(g, x,y,z, r, rim[#rim], 0.05, 18, soil)
    Turned.finish(g, start, 82)
end

-- Seven sides keep the taper, the rim and the earth in the distance.
function Pot.far(g, x, y, z, r)
    Turned.band(g, x,y,z, r, foot, top, 7, clay)
    Turned.band(g, x,y,z, r, top, rim[3], 7, lip)
    Turned.mound(g, x,y,z, r, rim[3], 0.05, 7, soil)
end

return Pot
