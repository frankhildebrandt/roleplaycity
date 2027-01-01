local Beds = require("games.linden.rest.beds")
local Places = require("games.linden.economy.places")
local Plan = require("games.linden.walkways.plan")
local Stations = require("games.linden.diving.stations")
local Requests = require("tests.fuzz.requests")
-- Places where a key does something: in front of a seat, a door, a car, a bed, a counter, a ladder or another player. Each
-- kind moves a player there and returns the action that fits.
local Spots = {}
local pick = Requests.pick
local random = math.random

local function around(value, reach) return value + (random() - 0.5) * 2 * reach end

local function put(sim, player, x, z, floor)
    player.x, player.z, player.yaw, player.speed = x, z, random() * 6 - 3, 0
    player.state.floor = floor or 0
    sim.interest:update(player)
    sim.world.occupants:update(player)
end

local function beside(sim, player, thing, reach, floor)
    put(sim, player, around(thing.x, reach), around(thing.z, reach), floor)
end

-- Something of this kind within 40 metres of any destination on the map.
local function near(kind)
    return function(sim, player)
        local list, x, z = {}, Requests.destination()
        sim.world.grid:visit(x - 40, z - 40, x + 40, z + 40, function(cell)
            for _, thing in ipairs(cell[kind] or {}) do list[#list + 1] = thing end
        end)
        if #list > 0 then beside(sim, player, pick(list), 0.8) end
        return "use"
    end
end

local kinds = {near("seats"), near("seats"), near("seats"), near("doors")}

-- A crate, a chair or anything else that can be carried away.
function kinds.load(sim, player)
    local thing = pick(sim.world.dynamic.list)
    if not thing or thing.held then return end
    beside(sim, player, thing, 0.8)
    player.yaw = math.atan2(player.x - thing.x, player.z - thing.z)
    return "take"
end

function kinds.counter(sim, player) beside(sim, player, pick(Places), 1.2) end

function kinds.water(sim, player)
    beside(sim, player, pick(Stations), 2)
    return "use"
end

function kinds.car(sim, player)
    local thing, angle = pick(sim.world.vehicles.list), random() * 2 * math.pi
    put(sim, player, thing.x + 1.7 * math.cos(angle), thing.z + 1.7 * math.sin(angle))
    return "ride"
end

function kinds.bed(sim, player)
    local beds = Beds.list(sim.world)
    if #beds > 0 then beside(sim, player, pick(beds), 1.3) end
    return "use"
end

-- Behind or in front of an ambulance, where its stretcher comes out.
function kinds.litter(sim, player)
    local list = {}
    for _, litter in pairs(sim.world.litters.list) do list[#list + 1] = litter end
    if #list == 0 then return end
    local litter, side = pick(list), pick({4, -4})
    if litter.stage == "car" then
        local van = litter.car
        put(sim, player, van.x + side * math.sin(van.yaw), van.z + side * math.cos(van.yaw))
    else
        beside(sim, player, litter, 1.5, litter.floor)
    end
    return "use"
end

function kinds.ladder(sim, player)
    local site, top = pick(Plan.sites), random(2) == 1
    local x, z = Plan.point(site, 0, top and -0.9 or 1)
    put(sim, player, x, z, top and Plan.level or 0)
    return "use"
end

function kinds.person(sim, player)
    local other = pick(sim.players)
    if other ~= player then beside(sim, player, other, 1, other.state.floor) end
end

local names = {}
for name in pairs(kinds) do names[#names + 1] = name end
table.sort(names, function(a, b) return tostring(a) < tostring(b) end)

-- Whoever sits, lies, climbs or carries something cannot be anywhere else a moment later.
local function free(player)
    local s = player.state
    return not (s.sitting or s.car or s.bed or s.climb or s.lift or s.carry or s.activity or s.ragdoll or s.depth or s.device
        or player.care or player.flight or player.shore or player.economy.rest > 0)
end

function Spots.visit(sim, player)
    return free(player) and kinds[pick(names)](sim, player) or nil
end

return Spots
