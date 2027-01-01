local Materials = require("games.linden.scenery.materials")
local design = require("games.linden.scenery.buildings.block.design")
local near = require("games.linden.scenery.buildings.block.near")
local far = require("games.linden.scenery.buildings.block.far")

local function roof(k, b, p)
    if p.flat then
        k:box(0, p.eave, 0, p.w + 0.5, 0.55, p.d + 0.5, Materials.asphalt + 0x425665)
        k:box(-p.w * 0.15, p.eave + 0.8, 0, p.w * 0.51, 1.6, p.d * 0.74, Materials.concrete + 0x877b72)
        return
    end
    k:gable(0, 0, p.w + 0.5, p.d + 0.5, p.eave, b.h, p.wall, p.roof, p.alongX)
    if not p.alongX and k.detail <= 1 then
        k:window(0, p.eave + 1.2, p.d / 2 + 0.25, 1.57, 1.48, k.glass)
    end
end

-- The same house from the courtyard: local +Z points away from the street.
local function turned(k, b)
    return setmetatable({g = k.g, b = setmetatable({facing = -b.facing}, {__index = b}), detail = k.detail}, getmetatable(k))
end

-- Post-war flats with a raised ground floor. Nobody can enter them.
return function(k, b)
    local p = design(b)
    roof(k, b, p)
    local draw = k.detail >= 2 and far or near
    draw(k, turned(k, b), p)
end
