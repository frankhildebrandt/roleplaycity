local Atlas = require("games.linden.island.atlas")
local Terrain = require("games.linden.island.terrain")
local Buckets = require("engine.world.buckets")
local Frame = require("games.linden.scenery.coast.frame")
local Quay = require("games.linden.scenery.coast.quay")
local Beach = require("games.linden.scenery.coast.beach")
local Pier = require("games.linden.scenery.coast.pier")
local Moorings = require("games.linden.scenery.coast.moorings")
local ropes = require("games.linden.scenery.coast.ropes")
local boat = require("games.linden.scenery.coast.boat")
local Dives = require("games.linden.scenery.dives")
local Coast = {}
local cells = Buckets.new(48)
local east, north, west = math.pi / 2, math.pi, -math.pi / 2

-- Index every cell touched by the footprint. Only the cell containing the centre draws it. A boat rides on the waves,
-- so it is no part of the scenery and has only its solid footprint here.
local function add(draw, x, z, yaw, w, d, h, color, y)
    if yaw == east or yaw == west then w, d = d, w end
    local site = {
        draw = draw, x = x, y = y or Terrain.height(x, z), z = z, yaw = yaw,
        w = w, d = d, h = h, color = color,
    }
    cells:add(site, x + 24 - w / 2, z + 24 - d / 2, x + 24 + w / 2, z + 24 + d / 2)
    return site
end

local function landing(port, x, z, signX, signZ, yaw, color)
    add(Pier.deck, x, z, yaw, 3.7, 23, 2.45, color, Terrain.sea)
    local u, v = x + 4.8 * math.cos(yaw) - 3 * math.sin(yaw), z - 4.8 * math.sin(yaw) - 3 * math.cos(yaw)
    local berth = add(nil, u, v, yaw, 3.9, 10.4, 3.4, color, Terrain.sea)
    berth.hull, berth.reachX, berth.reachZ, berth.links = boat, 2.8, 7.6, ropes
    Moorings[#Moorings + 1] = berth
    local board = add(Quay.board, signX, signZ, yaw, 3.9, 0.28, 2.72)
    board.title, board.route = port.name, port.target
end

local function promenade(x, z, yaw, color)
    add(Quay.flag, x, z, yaw, 0.22, 0.22, 7.6, color)
    for i = 1, 4 do
        add(Quay.bollard, x + i * 3 * math.cos(yaw), z - i * 3 * math.sin(yaw), yaw, 0.42, 0.42, 0.72)
    end
end

local sand, teal, coral, sky = 0xe7ad43, 0x237f80, 0xd75d43, 0x487fa1
landing(Atlas.ports[1], -3685, -744, -3600, -696, east, teal)
landing(Atlas.ports[2], 473, 3665, 432, 3593, north, coral)
promenade(-3601, -699, east, coral)
promenade(-3636, -682, east, teal)
promenade(429, 3604, north, teal)
promenade(454, 3622, north, coral)

for _, stack in ipairs({
    {348, 3554, 0, teal}, {348, 3557, 0, coral, sand}, {373, 3584, 0, coral}, {373, 3587, 0, sky, teal},
    {389, 3566, east, sky}, {393, 3566, east, sand, coral}, {468, 3561, 0, teal, sky}, {468, 3558, 0, coral},
}) do
    local x, z, yaw, color, top = unpack(stack)
    local cargo = add(Quay.container, x, z, yaw, 6.1, 2.46, top and 5.2 or 2.6, color)
    cargo.top = top
end

add(Beach.hut, 3256, -2109, west, 2.35, 2, 3.25, sky)
add(Beach.hut, 3256, -2112, west, 2.35, 2, 3.25, coral)
add(Quay.flag, 3253, -2105, west, 0.22, 0.22, 7.6, sand)
for _, spot in ipairs({
    {3280, -2134, teal}, {3276, -2121, coral}, {3282, -2106, sand}, {3275, -2094, sky},
    {3281, -2084, teal}, {3277, -2068, coral}, {3282, -2053, sky},
}) do
    local x, z, color = unpack(spot)
    add(Beach.parasol, x, z, 0, 0.12, 0.12, 3, color)
    add(Beach.chair, x + 1.4, z - 1.1, east, 1.45, 1.52, 1.66, color)
    add(Beach.chair, x + 1.4, z + 1.1, east, 1.45, 1.52, 1.66, color)
end

function Coast.populate(cell)
    Dives.populate(cell)
    local list = cells:at(cell.x, cell.z)
    if not list then return end
    for _, site in ipairs(list) do
        cell.solids[#cell.solids + 1] = site
        local x, z = site.x - cell.x, site.z - cell.z
        if site.draw and x >= -24 and x < 24 and z >= -24 and z < 24 then
            cell.coast = cell.coast or {}
            cell.coast[#cell.coast + 1] = site
        end
    end
end

function Coast.draw(g, cell, detail)
    Dives.draw(g, cell, detail)
    if not cell.coast then return end
    for _, site in ipairs(cell.coast) do site.draw(Frame.new(g, cell, site, detail), site) end
end

function Coast.label(fonts, cell)
    Dives.label(fonts, cell)
    if not cell.coast then return end
    for _, site in ipairs(cell.coast) do
        if site.title then Quay.label(fonts, site) end
    end
end

return Coast
