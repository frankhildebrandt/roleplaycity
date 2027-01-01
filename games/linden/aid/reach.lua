-- Who can help whom at this spot. The server and the hint on the screen ask the same questions.
local Hurt = require("games.linden.influence.catalog").hurt
local Levels = require("games.linden.levels")
local Medics = require("games.linden.aid.medics")
local Stations = require("games.linden.jobs.stations")
local Reach = {distance = 2.2, slack = 0.4}

-- Helping takes both hands without cuffs and firm ground.
function Reach.free(player)
    local s = player.state
    return player.created ~= false and not player.flight
        and not (s.car or s.carry or s.bed or s.sitting or s.ragdoll or s.climb or s.depth or s.device or s.lift
            or s.cuffs)
end

-- From a seat in the ambulance one reaches the stretcher beside it, and nobody else.
function Reach.attends(world, me, other)
    return world.litters ~= nil and me.created ~= false and not me.state.cuffs and world.litters:attends(me, other)
end

function Reach.ready(world, me, other)
    return Reach.free(me) or Reach.attends(world, me, other)
end

-- Somebody in a car or in the water has to come out first.
local function accessible(player)
    local s = player.state
    return player.created ~= false and not player.flight and not (s.car or s.depth or s.climb or s.lift)
end

-- Strangers notice somebody on the ground or limping. The clinic also recognises an intoxication and a bandage. In its own
-- buildings it examines everybody except colleagues, since painkillers may hide an injury.
function Reach.needs(me, other)
    local s = other.state
    if s.ragdoll or s.influence == Hurt.index then return true end
    return Medics.is(me) and (s.influence ~= nil or s.dressed == true
        or not Medics.is(other) and Stations.at(other.x, other.z) == 2)
end

local function height(state)
    return (state.bed or state.sitting) and 1.05 or state.ragdoll and 0.5 or 1.2
end

-- The distance to somebody on the same floor without a wall in between, or nothing.
function Reach.to(world, me, other, limit)
    if me == other or not accessible(other) then return end
    if world.litters and world.litters:inside(other) then return Reach.attends(world, me, other) and 1 or nil end
    if not Levels.same(me, other) then return end
    local dx, dz = other.x - me.x, other.z - me.z
    local distance = math.sqrt(dx*dx + dz*dz)
    if distance > (limit or Reach.distance) then return end
    local layer = Levels.view(world, me.state.floor)
    local from = {x = me.x, y = layer:height(me.x, me.z) + 1.4, z = me.z}
    local to = {x = other.x, y = layer:height(other.x, other.z) + height(other.state), z = other.z}
    return layer:trace(from, to) == 1 and distance or nil
end

-- The nearest person in front who needs help.
function Reach.find(world, me, players)
    if not Reach.free(me) then
        for _, other in pairs(me.state.car and players or {}) do
            if other.state and Reach.attends(world, me, other) and Reach.needs(me, other) then return other end
        end
        return
    end
    local found, nearest
    for _, other in pairs(players) do
        if other ~= me and other.id ~= me.id and other.state and Reach.needs(me, other) then
            local distance = Reach.to(world, me, other)
            local dx, dz = other.x - me.x, other.z - me.z
            local ahead = distance and (distance < 0.7 or -dx*math.sin(me.yaw) - dz*math.cos(me.yaw) > 0.3 * distance)
            if ahead and (not nearest or distance < nearest) then found, nearest = other, distance end
        end
    end
    return found
end

return Reach
