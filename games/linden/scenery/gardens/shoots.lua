local Model = require("games.linden.scenery.nature.model")
local Foliage = require("games.linden.scenery.nature.foliage")
local Shoots = {}

-- Each 64-key block has two free slots between broadleaf (1–30) and fir (33–64).
-- Cache the three near-view palettes there. The native cache rotates and scales the leaf meshes.
local function trimmed(g, colors, seed)
    Foliage.spray(g, 0,0.88,0, 0.407,0.177,seed,colors,3,24)
    for side = -1, 1, 2 do
        Foliage.spray(g, 0,0.46+0.086*side,0.319*side, 0.171,0.279,seed+side,colors,2,11)
    end
end

function Shoots.trimmed(k, x, y, z, h, palettes, seed)
    local tint = seed % #palettes
    local yaw = k.yaw + (seed%2)*math.pi + 0.096*math.sin(seed)
    Model.draw(k.g, x,y,z, h,0.45, 31+tint*64,yaw, trimmed,palettes[tint+1],17+tint)
end

local function rose(g, colors, seed)
    Foliage.tuft(g, 0,0.46,0, 0.56,0.54,seed,colors,3,6,true)
    Foliage.spray(g, 0,0.52,0, 0.581,0.477,seed,colors,3,21)
end

function Shoots.rose(g, x, y, z, h, palettes, tint, seed)
    Model.draw(g, x,y,z, h,0.69, 32+tint*64,seed*2.35, rose,palettes[tint+1],22+tint)
end

return Shoots
