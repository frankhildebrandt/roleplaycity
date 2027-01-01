local Harbour = require("games.linden.scenery.city.harbour")
local stores = require("games.linden.brands.stores")
local Prints = require("games.linden.scenery.prints")
local Buckets = require("engine.world.buckets")
local Seats = require("games.linden.seats")
local Terrain = require("games.linden.island.terrain")
local Frame = require("games.linden.scenery.city.frame")
local Furniture = require("games.linden.scenery.city.furniture")
local Lighting = require("games.linden.scenery.city.lighting")
local Market = require("games.linden.scenery.city.market")
local Fixtures = require("games.linden.scenery.city.fixtures")
local plan = require("games.linden.scenery.city.plan")
local City = {}

local sizes = {
    tree = {1.9, 1.9, 2.4}, pot = {0.98, 0.98, 1.24},
    lamp = {0.36, 0.36, 4}, banner = {0.36, 0.36, 4},
}
local displays, solids, seats = Buckets.new(48), Buckets.new(48), Buckets.new(48)
local lamps = {}

-- Grid coordinates identify tile centres. Buckets start at the upper left corner.
local function solid(x, z, w, d, h, y)
    local box = {x = x, z = z, w = w, d = d, h = h, y = y}
    solids:add(box, x - w / 2 + 24, z - d / 2 + 24, x + w / 2 + 24, z + d / 2 + 24)
    return box
end

-- Seats stream with their actual positions. A bench can straddle two cells.
local function fixture(item, model)
    local c, s = math.cos(item.yaw), math.sin(item.yaw)
    for _, part in ipairs(model.parts or {model}) do
        local w, d, h = unpack(part)
        local x, z = part.x or 0, part.z or 0
        if math.abs(s) > 0.5 then w, d = d, w end
        local box = solid(item.x + x*c + z*s, item.z + z*c - x*s, w, d, h, item.y)
        if model.brittle then box.brittle, box.item = model.brittle, item end
    end
    if not model.seat then return end
    for side = -1, 1, 2 do
        local x, z = item.x + side*model.seat*c, item.z - side*model.seat*s
        local yaw = item.yaw + (model.table and side*math.pi/2 or 0)
        seats:add({x = x, z = z, yaw = yaw, form = model.form}, x+24, z+24, x+24, z+24)
    end
end

plan(function(kind, x, z, degrees, title)
    local item = {
        kind = kind, x = x, z = z, seed = math.floor(x * 13 + z * 17) % 97,
        yaw = math.rad(degrees or 0), title = title, model = Fixtures[kind],
    }
    displays:add(item, x + 24, z + 24, x + 24, z + 24)
    if kind == "lamp" or kind == "banner" then lamps[#lamps + 1] = Lighting.place(item, true) end
    if item.model then
        item.y = Terrain.height(x, z)
        if item.model.light then item.light = Lighting.place(item, kind == "lantern") end
        fixture(item, item.model)
    elseif Market.colors[kind] then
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
    local positions = seats:at(cell.x, cell.z)
    if positions then
        cell.seats = cell.seats or {}
        for _, seat in ipairs(positions) do
            Seats.add(cell, seat.x - cell.x, seat.z - cell.z, seat.yaw, seat.form)
        end
    end
    cell.city = displays:at(cell.x, cell.z)
    for _, item in ipairs(cell.city or {}) do
        if item.model and item.model.water then
            cell.fountains = cell.fountains or {}
            table.insert(cell.fountains, {x = item.x, z = item.z, water = item.model.water})
        end
    end
end

function City.draw(g, cell, detail)
    if not cell.city then return end
    for _, item in ipairs(cell.city) do
        if item.model then
            if not item.fallen then item.model.draw(Frame.new(g, cell, item, detail), item) end
        else
            local draw = Furniture[item.kind] or Market.draw
            draw(g, item.x - cell.x, item.z - cell.z, detail, item)
        end
    end
end

function City.label(fonts, cell)
    if not cell.city then return end
    for _, item in ipairs(cell.city) do
        if item.kind == "shelter" then Harbour.poster(fonts,item) end
        if item.title and not item.fallen then
            local y, z, size = unpack(item.model.sign)
            local brand = stores[item.title]
            local font = brand and fonts[brand.face] or fonts.bold
            local s, c = math.sin(item.yaw), math.cos(item.yaw)
            local x, at = item.x + z*s, item.z + z*c
            if brand then
                Prints.mark(fonts, brand.tile, x-1.566*c, item.y+y, at+1.566*s, 0.438, item.yaw)
                size = math.min(size, 2.45/font:width(item.title,1,0.018))
            end
            font:sign(item.title, x, item.y + y, at, size, item.yaw + (z < 0 and math.pi or 0),
                brand and 0xfff0cf or 0xffe6ac, 0.018)
        end
    end
end

-- Local fixtures only cast light while their owning tile is present.
function City.glow(renderer, cell, power)
    if not cell.city or power <= 0 then return end
    for _, item in ipairs(cell.city) do
        if item.light and not item.fallen then Lighting.emit(renderer, item.light, power) end
    end
end

-- All street lamps of the town, so their light and halo already show from afar.
function City.lights(renderer, power)
    if power <= 0 then return end
    for _, lamp in ipairs(lamps) do Lighting.emit(renderer, lamp, power) end
end

return City
