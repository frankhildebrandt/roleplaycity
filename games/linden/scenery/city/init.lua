local Buckets = require("engine.world.buckets")
local Seats = require("games.linden.seats")
local Furniture = require("games.linden.scenery.city.furniture")
local Market = require("games.linden.scenery.city.market")
local plan = require("games.linden.scenery.city.plan")
local City = {}

local sizes = {
    tree = {1.9, 1.9, 2.4}, bench = {2.65, 0.84, 0.95}, pot = {0.98, 0.98, 1.24},
    lamp = {0.36, 0.36, 4}, banner = {0.36, 0.36, 4},
}
local displays, solids = Buckets.new(48), Buckets.new(48)
local lamps = {}

-- Grid coordinates identify tile centres. Buckets start at the upper left corner.
local function solid(x, z, w, d, h)
    local item = {x = x, z = z, w = w, d = d, h = h}
    solids:add(item, x - w / 2 + 24, z - d / 2 + 24, x + w / 2 + 24, z + d / 2 + 24)
end

plan(function(kind, x, z)
    local item = {kind = kind, x = x, z = z, seed = math.floor(x * 13 + z * 17) % 97}
    displays:add(item, x + 24, z + 24, x + 24, z + 24)
    if kind == "lamp" or kind == "banner" then lamps[#lamps + 1] = item end
    if Market.colors[kind] then
        Market.colliders(solid, x, z)
    else
        local size = sizes[kind]
        solid(x, z, size[1], size[2], size[3])
    end
end)

function City.populate(cell)
    local boxes = solids:at(cell.x, cell.z)
    if boxes then
        for _, box in ipairs(boxes) do cell.solids[#cell.solids + 1] = box end
    end
    cell.city = displays:at(cell.x, cell.z)
    if not cell.city then return end
    for _, item in ipairs(cell.city) do
        if item.kind == "bench" then
            cell.seats = cell.seats or {}
            for s = -1, 1, 2 do Seats.add(cell, item.x - cell.x + s * 0.56, item.z - cell.z, 0) end
        end
    end
end

function City.draw(g, cell, detail)
    if not cell.city then return end
    for _, item in ipairs(cell.city) do
        local draw = Furniture[item.kind] or Market.draw
        draw(g, item.x - cell.x, item.z - cell.z, detail, item)
    end
end

-- All street lamps of the town, so their light and halo already show from afar.
function City.lights(emit)
    for _, lamp in ipairs(lamps) do emit(lamp.x, lamp.z) end
end

return City
