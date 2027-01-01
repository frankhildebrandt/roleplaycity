local Game = require("games.linden")
local Atlas = require("games.linden.island.atlas")
local Lanes = require("games.linden.island.lanes")
local World = require("engine.world")
local objects = require("games.linden.placements")({})
local world = World.new(Game.layout.withObjects(objects))

local function walk(player, dx, dz, destination)
    local x, z = player.x + dx, player.z + dz
    world:move(player, dx, dz, Game.radius)
    assert(math.abs(player.x - x) + math.abs(player.z - z) < 0.001, "Blocked approach to " .. destination)
end

-- Approach from the road, then enter straight ahead with both local player slots.
local function enter(target)
    local dx, dz = math.sin(target.yaw), -math.cos(target.yaw)
    local distance = 0
    while Lanes.nearest(target.x - dx * distance, target.z - dz * distance) > 0 do
        distance = distance + 0.25
        assert(distance < 30, "No street in front of " .. target.id)
    end
    local visitor = {x = target.x - dx * distance, z = target.z - dz * distance}
    walk(visitor, dx * distance, dz * distance, target.id)
    for id = 1, 2 do
        local player = Game.spawn(id, "Guest")
        assert(Game.action(world, player, {player}, "travel:" .. target.id))
        assert(Game.location(world, player) == target.name)
        local step = target.distance + 1.6
        walk(player, -math.sin(player.yaw) * step, -math.cos(player.yaw) * step, target.id)
        assert(Game.location(world, player) == target.name)
    end
end

-- Check the full floor area, including overhangs, against terrain and reserved plots.
local function checkSite(site)
    if site.target.service or site.target.fixed or site.target.id == "baudi" then
        require("games.linden.scenery.city.plan")(function(kind, x, z)
            assert(math.abs(site.x-x) > site.rx+1 or math.abs(site.z-z) > site.rz+1,
                kind .. " inside " .. site.target.id)
        end)
        for _, other in ipairs(require("games.linden.island.buildings")) do
            assert(math.abs(site.x-other.x) > site.rx+other.w/2 or math.abs(site.z-other.z) > site.rz+other.d/2,
                other.kind .. " inside " .. site.target.id)
        end
    end
    local floor = world:height(site.x, site.z)
    for x = math.floor(site.x - site.rx), math.ceil(site.x + site.rx) do
        for z = math.floor(site.z - site.rz), math.ceil(site.z + site.rz) do
            assert(math.abs(world:height(x, z) - floor) < 0.001, "Uneven ground at " .. site.target.id)
            if site.target.fixed then
                assert(Lanes.nearest(x, z) >= 2.6, "Road reserve at " .. site.target.id)
            end
        end
    end
    for _, lot in ipairs(Atlas.plots) do
        assert(math.abs(site.x - lot.x) > site.rx + lot.w / 2 or
               math.abs(site.z - lot.z) > site.rz + lot.d / 2, "Occupied " .. lot.id)
    end
end

-- Shared models must stay attached to their own site, including seats outside the front wall.
local fixedSites = {
    {"deichhaus", 13}, {"kuestenvilla", 23}, {"moewenhof", 33},
    {"lotsenreihe", 31}, {"zwillingshaus", 45}, {"gaengeviertel", 29},
    {"pizzeria", 28}, {"zweitfaden", 3}, {"lindwurm", 3},
}
assert(#Atlas.plots == 8 and #objects.venues == #Atlas.venues and #Atlas.venues == 29)
local sites = {}
for i, target in ipairs(Atlas.venues) do sites[target.id] = objects.venues[i] end
for i, id in ipairs({"waescherei", "pizzeria", "zweitfaden", "lindwurm"}) do
    assert(Atlas.venues[25 + i] == Atlas.targets[id], id)
end
for _, entry in ipairs(fixedSites) do
    local id, seats = unpack(entry)
    local site = assert(sites[id])
    assert(site.target.id == id and site.target.fixed, id)
    for _, other in ipairs(objects.venues) do
        assert(site == other or math.abs(site.x - other.x) > site.rx + other.rx
            or math.abs(site.z - other.z) > site.rz + other.rz, id .. " overlaps " .. other.target.id)
    end
    for _, item in ipairs(objects.all) do
        if math.abs(item.cx - site.x) <= site.rx and math.abs(item.cz - site.z) <= site.rz then
            assert(item.fixed and not item.index, id .. " movable " .. item.shape.id)
            seats = seats - #(item.shape.seats or {})
        end
    end
    assert(seats == 0, id .. " seat count")
end

local boards = 0
for _, item in ipairs(objects.all) do
    if item.shape.id:match("^baudi_hof_reklame%d+$") then
        boards = boards + 1
        local gap = Lanes.nearest(item.x, item.z)
        assert(gap >= 3.8 and gap < 12)
        local posts = item.shape.id == "baudi_hof_reklame1" and {-1.94, 1.94} or {0}
        for _, offset in ipairs(posts) do
            local x, z = item.x + offset * item.c, item.z - offset * item.s
            assert(math.abs(world:height(x, z) - item.y) < 0.02, "Floating sign at " .. item.x)
            assert(world:blocked(x, z, Game.radius))
        end
    end
end
assert(boards == 9)
for i, target in ipairs(Atlas.venues) do
    local site = objects.venues[i]
    assert(site.target == target and site.lights)
    checkSite(site)
    enter(target)
end
print(("Checked %d streets, entrances and building sites"):format(#Atlas.venues))
