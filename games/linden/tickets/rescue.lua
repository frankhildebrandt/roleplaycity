-- Brings somebody who is stuck back to a place where they walked a moment ago. That leads through no locked door and no
-- control. Whoever arrived in cuffs, unconscious or in a car has no way back from there.
local Arrivals = require("games.linden.klint.airport.arrivals")
local Levels = require("games.linden.levels")
local Numbers = require("games.linden.aid.litter.numbers")
local Recovery = require("games.linden.economy.recovery")
local place = require("games.linden.character.position")
-- Metres between two marks of the trail, how many it has, and a jump that no walk explains. "peace" in seconds after a fight.
local Rescue = {step = 2, most = 12, jump = 6, peace = 300}

local function distance(one, other) return math.sqrt((one.x - other.x)^2 + (one.z - other.z)^2) end

local function helpless(player)
    return player.state.cuffs or player.economy.rest > 0 or Numbers.lying(player.state)
end

-- Remember the way of everybody on foot. A seat or a fall interrupts it and does not end it.
function Rescue.follow(player)
    local state, trail = player.state, player.trail
    if helpless(player) or state.car or state.depth or player.wading or player.flight then
        player.trail = nil
        return
    end
    if state.sitting or state.bed or state.climb or player.climbing or state.lift or state.ragdoll then return end
    local last = trail and trail[#trail]
    local moved = last and distance(last, player)
    if not last or moved > Rescue.jump then trail = {} elseif moved < Rescue.step then return end
    trail[#trail + 1] = {x = player.x, z = player.z, yaw = player.yaw, floor = state.floor}
    if #trail > Rescue.most then table.remove(trail, 1) end
    player.trail = trail
end

-- Stand at a mark, or say that there is no room.
local function back(sim, player, mark)
    local floor = mark.floor
    if not place(sim.world, player, sim.players, floor, mark, nil, sim.game.radius) then return false end
    return player.state.floor == floor and distance(player, mark) < 4
end

local function move(sim, player)
    local from = {x = player.x, z = player.z, yaw = player.yaw, floor = player.state.floor}
    local zone = Arrivals.zone(from.x, from.z)
    for _, mark in ipairs(player.trail or {}) do
        if distance(mark, from) >= Rescue.step and Arrivals.zone(mark.x, mark.z) == zone and back(sim, player, mark) then return true end
    end
    player.x, player.z, player.yaw, player.state.floor = from.x, from.z, from.yaw, from.floor
    if not Levels.view(sim.world, from.floor):blocked(from.x, from.z, sim.game.radius) then return false end
    if back(sim, player, from) and Arrivals.zone(player.x, player.z) == zone then return true end
    player.x, player.z, player.yaw, player.state.floor = from.x, from.z, from.yaw, from.floor
    return false
end

-- Returns "done" and the distance, or why it did not work.
function Rescue.try(sim, player)
    if helpless(player) or player.flight then return "busy" end
    if player.fight and sim.tick - player.fight < Rescue.peace * 60 then return "fight" end
    if player.state.car or player.state.depth then return "none" end
    Recovery.collapse(sim.service, player)
    player.state.ragdoll, player.climbing, player.perched = nil, nil, nil
    local from = {x = player.x, z = player.z}
    local done = move(sim, player)
    sim.interest:update(player)
    if sim.world.occupants then sim.world.occupants:update(player) end
    if not done then return "none" end
    player.trail = nil
    return "done", distance(from, player)
end

return Rescue
