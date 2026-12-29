local Bridges = require("games.linden.klint.bridges")
local Street = require("games.linden.klint.streets")
local Freight = require("games.linden.klint.freight")
local Plan = require("games.linden.klint.plan")
local Park = require("games.linden.klint.park")
local Houses = require("games.linden.klint.houses")
local City = {lights = Street.lights}
local heights = {
    quay = {12, 18}, loft = {11, 15}, tenement = {15, 13}, mill = {9, 15},
    estate = {24, 26}, finance = {45, 98}, luxury = {19, 36},
}

-- Assign each shop to a single street address, independent of tile loading order.
local addresses = {
    [11592] = {[240]=1, [384]=2},
    [11784] = {[-240]=1, [-144]=2, [-96]=3, [144]=1, [528]=1},
    [11880] = {[240]=2, [576]=2, [912]=1, [1008]=2},
    [12072] = {[-192]=1, [-96]=2},
    [12168] = {[960]=3},
    [12360] = {[336]=1, [432]=2},
}

local function build(cell, x, width, seed, shop)
    local style, facing = cell.style, cell.sz
    local band = heights[style]
    local h = band[1] + seed % (band[2]+1)
    if style == "finance" and cell.x == 384 and cell.z == 12336 then h = 175 end
    local d = 22 + math.floor(seed/19)%12
    local z = cell.z + facing*(13-d/2)
    local b = {kind="block", x=x, y=0, z=z, w=width, d=d, h=h, seed=seed, style=style, facing=facing, shop=shop}
    cell.houses[#cell.houses+1] = b
    cell.solids[#cell.solids+1] = b
end

function City.populate(cell)
    local x, z = cell.x, cell.z
    cell.klint, cell.buildings, cell.plots, cell.houses = true, {}, {}, {}
    Bridges.populate(cell)
    cell.name, cell.style = Plan.district(x,z)
    Street.populate(cell)
    if not Plan.block(x,z) then
        local crossing = Plan.deck(x,z-24) or Plan.deck(x,z+24)
        if crossing then cell.name = crossing.name
        elseif Plan.shore(x,z) < 0 then cell.name = "Klint · Reede" end
        cell.style = nil
        return
    end
    if cell.style == "park" then return Park.populate(cell) end
    if x <= -288 and z >= 11904 and z <= 12048 then return Freight.populate(cell) end
    local row = cell.sz == -1 and addresses[z-24]
    local shop = row and row[x] and Houses.shops[cell.style][row[x]]
    local seed = cell.variant
    local start = x - cell.sx*5
    if cell.style == "tenement" or (cell.style == "loft" and seed%3 ~= 0) then
        build(cell, start-9, 17.9, seed, shop)
        build(cell, start+9, 17.9, seed+67)
    else
        local w = 29 + seed%8
        build(cell, start, w, seed, shop)
    end
end

function City.draw(g, cell, detail)
    Bridges.draw(g,cell,detail)
    Street.draw(g,cell,detail)
    if cell.freight then return Freight.draw(g,cell,detail) end
    if cell.style == "park" then return Park.draw(g,cell,detail) end
    for _, b in ipairs(cell.houses) do
        if detail == 3 then
            Houses.draw(g,b,detail)
        else
            local localHouse = setmetatable({x=b.x-cell.x, z=b.z-cell.z}, {__index=b})
            Houses.draw(g,localHouse,detail)
        end
    end
end

function City.horizon(g, patch)
    for x = patch.x+24, patch.x+patch.size, 48 do
        for z = patch.z+24, patch.z+patch.size, 48 do
            local cell = {x=x, z=z, solids={}, seats={}}
            City.populate(cell)
            City.draw(g, cell, 3)
        end
    end
end

function City.label(fonts, cell)
    for _, b in ipairs(cell.houses) do
        if b.shop then Houses.label(fonts,b,b.x,b.z) end
    end
end

return City
