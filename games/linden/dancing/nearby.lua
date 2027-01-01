local Dance = require("games.linden.gestures.dance")
local Levels = require("games.linden.levels")
local Travel = require("games.linden.dancing.travel")

-- Who somebody means on the floor. Server and client ask the same question, the client with the direction of its view.
local Nearby = {}

local function visible(other)
    local s = other.state
    return s and (not other.managed or other.created) and not (s.car or s.bed or s.ragdoll or s.depth) and not other.flight
end

function Nearby.dancing(other)
    return Dance.current(other.state) ~= nil
end

-- The closest person, or the one nearest to the middle of the view if "yaw" gives the heading of the camera.
function Nearby.find(me, players, yaw, accept)
    local best, least
    for _, other in pairs(players) do
        if other.id ~= me.id and visible(other) and Levels.same(me, other) and not (accept and not accept(other)) then
            local way = Travel.distance(me, other)
            if way <= Travel.reach and way > 0 then
                local cost = way
                if yaw then
                    local ahead = (-(other.x - me.x) * math.sin(yaw) - (other.z - me.z) * math.cos(yaw)) / way
                    cost = (1 + way / 4) * (1.6 - ahead)
                end
                if not least or cost < least then best, least = other, cost end
            end
        end
    end
    return best
end

return Nearby
