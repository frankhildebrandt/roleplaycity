local stores = require("games.linden.brands.stores")
local Materials = require("games.linden.scenery.materials")
local patina = require("games.linden.scenery.buildings.patina")
local Frame = require("games.linden.scenery.buildings.coastline.frame")
local Roof = require("games.linden.scenery.buildings.coastline.roof")
local Walls = require("games.linden.scenery.buildings.terrace.walls")
local Details = require("games.linden.scenery.buildings.terrace.details")

local brick = Materials.palette(Materials.brick, {0x974133, 0x7a3d32, 0xa8543e, 0x8c4d42, 0x722f29})
local stucco = Materials.palette(Materials.plaster, {0xe9c690, 0xf2e5cd, 0xb9c9b8, 0xd89574, 0xa5bcbd, 0xf1d6b3})
local wood = Materials.palette(Materials.planks, {0x95614d, 0x516960, 0x653a2e, 0x4d6265})
local paint = {0x174c50, 0x782d39, 0x265347, 0x28455d, 0x553b31, 0x246574, 0x664554}
local clay, slate, copper = Materials.roof+0xa34532, Materials.roof+0x3c505d, Materials.roof+0x527b71

local function design(b)
    local style, seed = b.style, b.seed
    local w, d = Frame.size(b)
    local business = style == "kontor" or style == "warehouse"
    local palette = stucco
    if business or style == "gable" or (style == "village" and seed%2 == 0) then palette = brick end
    if style == "timber" then palette = wood end
    local gable = style == "gable" or style == "warehouse" or
                  (style == "village" and seed%3 == 0) or (style == "coast" and seed%2 == 0)
    local form = gable and (seed%3 == 0 and "gable" or "steps") or "dormers"
    local roof = seed%3 == 1 and clay or slate
    if style == "bay" then form = "mansard" end
    if style == "kontor" or (style == "coast" and seed%3 == 0) then roof = copper end
    local wall = palette[(seed%#palette)+1]
    wall, roof = patina(b, wall, roof)
    return {
        w = w, d = d, h = b.h, eave = 4.2 + (b.floors-1)*3.05,
        wall = wall, roof = roof, form = form, gable = gable,
        stone = style == "timber" and 0x59372a or (business and 0xd2b188 or 0xf2e4c9),
        paint = stores[b.name] and stores[b.name].paint or paint[math.floor(seed / 3)%#paint + 1], business = business,
        freight = style == "warehouse",
    }
end

-- Different rooflines, with full party walls behind the recessed drainpipes.
return function(k, b)
    if b.yaw == 90 then k = Frame.turn(k) end
    local p = design(b)
    Walls.draw(k, p)
    if b.style == "kontor" then
        Details.attic(k, p)
    else
        Roof.draw(k, p)
    end
    if k.detail < 2 then Details.front(k, p) end
end
