-- What somebody has in front of them, as their own client sees it. The server checks everything again.
local Barriers = require("games.linden.police.barriers")
local Breach = require("games.linden.doors.breach")
local Own = require("games.linden.jobs.own")
local Reach = require("games.linden.garage.reach")
local nearby = require("games.linden.social.nearby")
local Surroundings = {trace = 2, most = 12}

-- Somebody on foot with free hands.
function Surroundings.free(view)
    local state = view.me and view.me.state
    return state ~= nil and not (state.cuffs or state.car or state.ragdoll or state.depth or state.climb or state.lift)
end

-- The same for somebody at work.
function Surroundings.ready(view)
    local base = Own.base(view)
    return (base == 1 or base == 2) and Surroundings.free(view)
end

-- Everybody within reach. Whoever stands in front comes first.
function Surroundings.people(view)
    local me, world, list = view.me, view.world, {}
    local ahead, side = -math.sin(me.yaw), -math.cos(me.yaw)
    for _, other in pairs(view.players or {}) do
        local close = other ~= me and (other.x - me.x)^2 + (other.z - me.z)^2 < Surroundings.most^2
        local car = close and other.state.car and world.vehicles.list[other.state.car]
        local distance
        if not close then distance = nil
        elseif car then distance = other.state.cuffs and Reach.near(world, me, car) and math.sqrt((car.x - me.x)^2 + (car.z - me.z)^2)
        else distance = nearby(world, me, other) end
        if distance then
            local x, z = other.x - me.x, other.z - me.z
            local turned = (x * ahead + z * side) / math.max(0.1, math.sqrt(x * x + z * z))
            list[#list + 1] = {player = other, rank = distance + (turned < 0.3 and 4 or 0)}
        end
    end
    table.sort(list, function(a, b) return a.rank < b.rank or a.rank == b.rank and a.player.id < b.player.id end)
    for i, entry in ipairs(list) do list[i] = entry.player end
    return list
end

function Surroundings.car(view)
    return Reach.list(view.world, view.me)[1]
end

local function closest(list, me, range)
    local best, distance = nil, range^2
    for _, item in pairs(list) do
        local d = (item.x - me.x)^2 + (item.z - me.z)^2
        if d < distance then best, distance = item, d end
    end
    return best
end

function Surroundings.found(view)
    return closest(view.inbox.police.traces, view.me, Surroundings.trace)
end

-- The broken door here, and whether the police already sealed it.
function Surroundings.door(view)
    local door = Breach.near(view.world, view.me)
    return door, door and Breach.sealed(view.world, door)
end

function Surroundings.barrier(view)
    if (view.me.state.floor or 0) ~= 0 or not view.world.barriers then return end
    return closest(view.world.barriers.list, view.me, Barriers.reach)
end

return Surroundings
