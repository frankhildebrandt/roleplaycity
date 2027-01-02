local Port = require("games.linden.klint.ferry_port")
local rubbish = require("games.linden.island.quay_rubbish")
local Terminal = require("games.linden.klint.airport.terminal")
local Klint = require("games.linden.klint.city")
local district = require("games.linden.districts")
local Seats = require("games.linden.seats")
local Berth = require("games.linden.berth")
local Brittle = require("games.linden.brittle")
local Locksmith = require("games.linden.police.locksmith")
local Doors = require("games.linden.placements.haustueren")
local Island = require("games.linden.island")
local Streets = require("games.linden.island.streets")
local Booths = require("games.linden.payphone.booths")
local Terminals = require("games.linden.island.terminals")
local objects = require("games.linden.placements")(require("games.linden.placements.bauplan"))
Doors.register(objects)
Terminal.register(objects)
Locksmith.stand(objects)
local Layout = {
    size = objects.size, extent = require("games.linden.island.atlas").extent,
    terrain = require("games.linden.island.terrain"),
    objects = objects, clearance = 2.08, above = require("games.linden.levels").surface,
}

local function solid(cell, x, z, w, d, h)
    local box = {x = cell.x + x, z = cell.z + z, w = w, d = d, h = h}
    cell.solids[#cell.solids + 1] = box
    return box
end

local function bench(cell, x, z)
    cell.benches[#cell.benches + 1] = {x = x, z = z}
    solid(cell, x, z, 2.65, 0.84, 0.95)
    for _, side in ipairs({-1, 1}) do Seats.add(cell, x + side * 0.56, z - 0.05, 0, "quay") end
end

local function cafeTable(cell, room, x, z)
    room.tables[#room.tables + 1] = {x = x, z = z}
    solid(cell, x, z, 2.4, 1.4, 1.05)
    for _, side in ipairs({-1, 1}) do
        Seats.add(cell, x + side * Seats.chairOffset, z, side * math.pi / 2, "folding")
    end
end

local function shop(cell, index, x, business, placements)
    local door = Doors.quay(placements, cell, index, x)
    local room = {
        door = door, x = x, index = index, tables = {},
        title = business[1], sign = business[2], plaque = business[3], fitted = business.fitted,
    }
    cell.shops[index] = room
    local east, size = rubbish(cell.seed + index)
    solid(cell, x + east, -11.59, size.w, size.d, size.h)
    if room.fitted then return end
    solid(cell, x, -11, 12.8, 0.28, 16)
    for _, side in ipairs({-1, 1}) do
        solid(cell, x + side * 6.28, -5.5, 0.24, 11, 16)
        solid(cell, x + side * 3.7, 0, 5.4, 0.28, 16)
    end
    solid(cell, x + 0.95, -10.28, 8.5, 0.84, 3.3)
    solid(cell, x + 1.5, -7.65, 6.4, 1.1, 1.08)
    cafeTable(cell, room, x - 3.75, -2.6)
    cafeTable(cell, room, x - 3.75, -6.5)
    cafeTable(cell, room, x + 4.35, -3)
    for _, side in ipairs({-1, 1}) do
        cafeTable(cell, room, x + side * 4.2, 2.65)
        solid(cell, x + side * 5.75, 0.55, 0.85, 0.85, 1.4)
    end
end

local function park(cell)
    solid(cell, 0, -5.5, 5.85, 5.85, 1)
    solid(cell, 0, -5.5, 2.2, 2.2, 2.9)
    cell.trees = {}
    for _, side in ipairs({-1, 1}) do
        for i = 1, 3 do
            local x, z = (9 + i * 2.25) * side, 5 - i * 5.5
            cell.trees[#cell.trees + 1] = {x = x, z = z}
            solid(cell, x, z, 1.9, 1.9, 2.4)
        end
        for _, z in ipairs({-2, -10}) do bench(cell, 5 * side, z) end
    end
end

local function generate(cell, placements)
    cell.seed = (cell.i * 13 + cell.j * 17) % 31
    cell.shops, cell.benches, cell.seats = {}, {}, {}
    placements:populate(cell)
    Port.populate(cell)
    Berth.populate(cell)
    if cell.z > 10000 then return Klint.populate(cell) end
    Streets.populate(cell)
    Terminals.populate(cell)
    Booths.populate(cell)
    local row = district(cell.i, cell.j)
    if not row then return Island.populate(cell, placements) end
    cell.name, cell.park, cell.quay = row.name, row.park, true
    if row.park then
        park(cell)
    else
        for index, business in ipairs(row) do shop(cell, index, (index - 2) * 12.8, business, placements) end
        if not cell.shops[2].fitted then solid(cell, 2.15, 1.25, 0.76, 0.6, 1.05) end
    end
    for _, sign in ipairs({-1, 1}) do
        solid(cell, sign * 7.15, 6.3, 1.9, 1.9, 2.4)
        solid(cell, sign * 17.8, 7.6, 1.9, 1.9, 2.4)
        bench(cell, sign * 10.1, 7.5)
        solid(cell, sign * 4.8, 8.6, 0.36, 0.36, 4)
        solid(cell, sign * 10, -16.9, 1.9, 1.9, 2.4)
    end
    solid(cell, 0, 20.5, 38.6, 6.5, 1)
end

-- Share the island definition while keeping the local workshop's object index independent.
function Layout.withObjects(placements)
    Doors.register(placements)
    Terminal.register(placements)
    Locksmith.stand(placements)
    return {
        size = Layout.size, extent = Layout.extent, terrain = Layout.terrain, clearance = Layout.clearance,
        objects = placements, generate = function(cell)
            generate(cell, placements)
            Brittle.register(cell)
        end,
    }
end

function Layout.generate(cell)
    generate(cell, objects)
    Brittle.register(cell)
end

function Layout.room(world, point)
    local cell = world.grid:at(point.x, point.z)
    if not cell then return end
    -- The club's street label extends past the rail. The room ends at the sliding leaves.
    local club = cell.clubRoom
    if club and (world.level or 0) == 0 and (point.state and point.state.floor or 0) == 0
        and point.z < club.door.z and point.z > club.z - club.rz and math.abs(point.x - club.x) < club.rx then
        return club
    end
    if point.z >= cell.z or point.z <= cell.z - 11 then return end
    for _, shop in ipairs(cell.shops) do
        if math.abs(point.x - shop.door.x) < 6.4 then return shop end
    end
end

return Layout
