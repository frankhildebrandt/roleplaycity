local stores = require("games.linden.brands.stores")
local Materials = require("games.linden.scenery.materials")
local patina = require("games.linden.scenery.buildings.patina")
local Frame = require("games.linden.scenery.buildings.coastline.frame")
local Walls = require("games.linden.scenery.buildings.coastline.walls")
local Roof = require("games.linden.scenery.buildings.coastline.roof")
local Signs = require("games.linden.scenery.buildings.coastline.signs")
local Coastline = {label = Signs.label}

local plaster, brick, boards = Materials.plaster, Materials.brick, Materials.planks
local clay, slate = Materials.roof + 0xad5139, Materials.roof + 0x455662
local reed = Materials.grass + 0x817361
local shops = {
    {form = "dormers", wall = plaster + 0xe9bf85, roof = clay},
    {form = "gable", wall = boards + 0xa5bcbd, roof = slate},
    {form = "mansard", wall = plaster + 0xe2dcca, roof = slate},
    {form = "steps", wall = brick + 0xac5946, roof = clay},
}
local homes = {
    {form = "hip", wall = plaster + 0xf6f1dc, roof = reed},
    {form = "cross", wall = brick + 0xa85c49, roof = clay},
    {form = "long", wall = brick + 0x975145, roof = reed},
    {form = "cape", wall = boards + 0x97aba3, roof = clay},
}
local paint = {0x21584f, 0x234866, 0x8a3934, 0x2a484c, 0x476551, 0x324360, 0x723745}
local wash = {0xe3aa83, 0xadc4b2, 0xe2d7b6, 0xc98b65, 0xe3dbce}
local stain = {0xd4dedb, 0x97abab, 0xb8c1cf, 0xbb8464, 0x68908c}

local function plan(b, types)
    local w, d = Frame.size(b)
    local seed = b.seed
    local style = types[seed % #types + 1]
    local wall = style.wall
    if math.floor(seed / 4) % 2 == 1 then
        if wall >= boards then wall = boards + stain[seed % #stain + 1]
        elseif wall >= brick then wall = brick + (seed % 3 == 0 and 0x904737 or 0xc07459)
        elseif types == shops then wall = plaster + wash[seed % #wash + 1] end
    end
    local aged, roof = patina(b, wall, style.roof)
    return {
        w = w, d = d, h = b.h, form = style.form, wall = aged, roof = roof,
        paint = stores[b.name] and stores[b.name].paint or paint[seed % #paint + 1], reed = style.roof == reed,
        gable = style.form == "gable" or style.form == "steps" or style.form == "hip",
    }
end

function Coastline.shop(k, b)
    if b.yaw == 90 then k = Frame.turn(k) end
    local p = plan(b, shops)
    local span = p.gable and p.w or p.d
    local rise = math.min(math.max(span * 0.34, 2.65), 4.65)
    p.eave = math.max(6.48, p.h - rise)
    p.floors = math.max(1, math.floor((p.eave - 3.94) / 2.93 + 0.4))
    Walls.draw(k, p)
    Roof.draw(k, p)
end

function Coastline.home(k, b)
    if b.yaw == 90 then k = Frame.turn(k) end
    local p = plan(b, homes)
    p.eave = 3.13 + (b.h - 7.2) * 0.19
    Walls.draw(k, p)
    Roof.draw(k, p)
end

function Coastline.flue(b)
    local x, z = Roof.flue(plan(b, b.kind == "captain" and homes or shops), b.seed)
    if b.yaw == 90 then return Frame.place(x, z) end
    return x, z
end

return Coastline
