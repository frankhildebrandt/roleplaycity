-- Where the hands of two people meet who hand something over. Both figures ask with the two swapped and get the same
-- place, so nobody needs to know the arm of the other one.
local Bags = require("games.linden.gear.bags")
local Look = require("games.linden.character.look")
local Stature = require("games.linden.character.stature")
local sin, cos, max, sqrt = math.sin, math.cos, math.max, math.sqrt
-- Heights as a share of the eyes, before the chest and clear of a table. A bag over a table needs more room below.
local standing, seated, lifted = 0.71, 0.77, 0.97
-- How far the place moves ahead of somebody who does not face the other one, in metres. Face to face it cancels out.
local ahead = 0.16
-- People further apart meet higher, because a level arm reaches further. Metres per metre beyond an easy distance.
local easy, climb = 1.2, 0.20
local Meeting = {}

-- The height at which somebody would hand it over on their own, in metres above their floor.
function Meeting.height(state)
    local body, height = Look.size(state.look)
    local share = state.sitting and (Bags[state.passGood] and lifted or seated) or standing
    return Stature.eyeHeight(body, state.sitting, height) * share
end

local function floor(player, world)
    return (world and world:height(player.x, player.z) or 0) + (player.lift or player.state.lift or 0)
end

-- The place in the world from the heights that both of them prefer.
function Meeting.place(one, other, first, second, world)
    local far = sqrt((one.x - other.x)^2 + (one.z - other.z)^2) - easy
    return (one.x + other.x) / 2 - ahead * (sin(one.yaw) + sin(other.yaw)),
           (floor(one, world) + first + floor(other, world) + second) / 2 + climb * max(0, far),
           (one.z + other.z) / 2 - ahead * (cos(one.yaw) + cos(other.yaw))
end

-- Straight ahead of somebody whose partner is not in sight.
function Meeting.alone(one, first, world)
    return one.x - 0.5 * sin(one.yaw), floor(one, world) + first, one.z - 0.5 * cos(one.yaw)
end

return Meeting
