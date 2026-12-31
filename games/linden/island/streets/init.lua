local Buckets = require("engine.world.buckets")
local Terrain = require("games.linden.island.terrain")
local Plan = require("games.linden.island.streets.plan")
local Refuges = require("games.linden.island.streets.refuges")
local Surface = require("games.linden.island.streets.surface")
local Island = require("games.linden.scenery.streets.refuge")
local avenues = require("games.linden.island.streets.avenues")
local solids = Buckets.new(48)
local Streets = {}

local function add(item)
    local x, z = item.x, item.z
    item.y = Terrain.height(x, z)
    solids:add(item, x + 24 - item.w/2, z + 24 - item.d/2, x + 24 + item.w/2, z + 24 + item.d/2)
    Surface.own(item, x, z)
end

for _, r in ipairs(Plan.roads) do
    avenues(r, add)
    if r.refuge then
        for sign = -1, 1, 2 do
            local t = r.refuge + sign * (Refuges.tip + Refuges.gap) / 2
            local x, z = Plan.point(r, t, Refuges.offset)
            local refuge = {kind = "refuge", x = x, z = z, sign = sign, w = Refuges.half * 2,
                            d = Refuges.tip - Refuges.gap, h = 2.22, brittle = 45}
            add(refuge)
            refuge.item = Island.post(refuge)
        end
    end
end

function Streets.populate(cell)
    cell.streets = Surface.tiles:at(cell.x, cell.z)
    local boxes = solids:at(cell.x, cell.z)
    if boxes then
        for _, box in ipairs(boxes) do cell.solids[#cell.solids + 1] = box end
    end
end

return Streets
