-- Every public telephone and who can use it. Booths are found through their solid boxes of the kind "phone", so one that
-- a car has knocked over is gone until it stands again. What hangs on a wall has a row in the list, and another
-- telephone needs nothing but one more row.
local Actions = require("games.linden.economy.actions")
local Plan = require("games.linden.klint.plan")
local Kcpd = require("games.linden.klint.kcpd.site")
-- Metres to both sides and in front, and how much further the cord reaches once somebody talks.
local Sites = {walls = {}, side = 0.55, front = 1.5, cord = 0.45}

-- The yaw points from the wall into the room.
local function wall(name, x, z, yaw)
    Sites.walls[#Sites.walls + 1] = {name = name, x = x, z = z, yaw = yaw}
end

for i = 0, 1 do
    wall("Flughafen", 81.06 + 0.82*i, 13073.29, 0)
    wall("Flughafen", 68.43 + 0.82*i, 13065.79, math.pi)
end
wall("KCPD, Gewahrsam", Kcpd.x - 12.5, Kcpd.z + 40.11, 0)

-- Whether somebody stands there with a free hand.
local function ready(player)
    local state = player.state
    return state and not player.flight and not Actions.busy(player) and not state.sitting and not state.depth
        and (state.floor or 0) == 0
end

-- How far somebody stands from the middle of the front, or nothing if that is too far away.
local function distance(site, player, slack)
    local dx, dz = player.x - site.x, player.z - site.z
    local c, s = math.cos(site.yaw), math.sin(site.yaw)
    local aside, ahead = math.abs(dx*c - dz*s), dx*s + dz*c
    if aside <= Sites.side + slack and ahead > 0 and ahead <= Sites.front + slack then return aside end
end

local function nearest(world, player, slack)
    if not ready(player) then return end
    local best, least
    local function try(site)
        local away = distance(site, player, slack)
        if away and (not best or away < least) then best, least = site, away end
    end
    for _, site in ipairs(Sites.walls) do try(site) end
    local reach = Sites.front + slack
    world:solids(player.x - reach, player.z - reach, player.x + reach, player.z + reach, function(box)
        if box.kind == "phone" then try(box) end
    end)
    return best
end

-- The telephone in front of somebody.
function Sites.at(world, player)
    return nearest(world, player, 0)
end

local function same(a, b) return a.x == b.x and a.z == b.z end
Sites.same = same

-- Whether somebody who talks is still close enough to this telephone, and it still stands.
function Sites.holds(world, player, site)
    if not ready(player) or site.id and world.open[site.id] then return false end
    return distance(site, player, Sites.cord) ~= nil
end

function Sites.name(site)
    return site.name or Plan.district(site.x, site.z)
end

return Sites
