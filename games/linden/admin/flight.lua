local Airfield = require("games.linden.klint.airport.airfield")
local Actions = require("games.linden.economy.actions")
local Collision = require("engine.world.collision")
local Vehicles = require("games.linden.vehicles.collision")
local Levels = require("games.linden.levels")
local place = require("games.linden.character.position")
local settle = require("games.linden.tenancy.threshold")
local Flight = {}

-- A flight is never a checkpoint. Land on a supported surface or return to the last safe start. Somebody hidden may find
-- the flat or garage there rented or closed by somebody else meanwhile and then stands in front of its door.
function Flight.land(sim, player, returnHome)
    local home = player.flight
    if not home then return "updated" end
    if player.hidden then sim:hide(player, false) end
    local others = {}
    for id, other in pairs(sim.present) do
        if other ~= player then others[id] = other end
    end
    local function stand(point, floor)
        return place(sim.world, player, others, floor, point, nil, sim.game.radius)
    end
    local landed = not returnHome and (sim.soloLab or not Airfield.contains(player.x, player.z)) and stand(player, 0)
    if not landed and not stand(home, home.floor) then
        stand(sim.game.spawn(player.id, player.name), 0)
    end
    player.flight, player.state.lift, player.move, player.speed = nil, nil, nil, 0
    sim.world.occupants:update(player)
    sim.interest:update(player)
    if home.mode == "hidden" then settle(sim, player, home.lease) end
    return landed and "landed" or "returned"
end

local function clear(world, player, x, y, z, radius)
    if world.occupants:occupied(player, x, z, y, radius) then return false end
    if Vehicles.pedestrian(world.vehicles.list, x, z, radius, y) then return false end
    return not world:solids(x-radius, z-radius, x+radius, z+radius, function(box)
        local bottom = box.y or 0
        return bottom < y + 1.83 and bottom + box.h > y + (box.step or 0.04)
            and Collision.overlaps(box, x, z, radius)
    end)
end

function Flight.set(sim, player, mode)
    if mode == "off" then return Flight.land(sim, player) end
    if not sim.soloLab and Airfield.contains(player.x, player.z) then return "busy" end
    if mode ~= "fly" and mode ~= "noclip" then return "invalid" end
    local world, state = sim.world, player.state
    if not player.flight then
        if state.sitting or state.device or state.depth or Actions.busy(player) then return "busy" end
        if player.wading then
            if world.terrain.blocked(player.x, player.z) then return "busy" end
            require("games.linden.diving.shore").clear(player)
        end
        player.flight = {x = player.x, z = player.z, yaw = player.yaw, floor = state.floor}
        state.lift = Levels.rise(world.objects, state.floor, player.x, player.z)
        state.floor, state.wave, state.emote = 0, 0, nil
    elseif mode == "fly" and not clear(world, player, player.x, world.groundHeight(player, player.x, player.z),
            player.z, sim.game.radius) then
        return "space"
    end
    player.flight.mode, player.move, player.speed, player.turnRate = mode, nil, 0, nil
    world.occupants:update(player)
    return "updated"
end

-- Reuse the two movement modifiers for ascent and descent. The server alone integrates the position.
function Flight.step(world, player, move, dt, radius)
    if not move then return end
    local up = (move.run and 1 or 0) - (move.control and 1 or 0)
    if up == 0 and move.x == 0 and move.z == 0 then return end
    local x, z = player.x + move.x * 16 * dt, player.z + move.z * 16 * dt
    if math.max(math.abs(x), math.abs(z)) + radius >= world.grid.edge then return end
    local ground = world:height(x, z)
    local y = world.groundHeight(player, player.x, player.z) + up * 6 * dt
    y = math.max(ground, math.min(ground + 40, y))
    if player.flight.mode == "fly" then
        if not clear(world, player, x, y, z, radius) then
            x, z = player.x, player.z
            ground = world:height(x, z)
            y = ground + math.max(0, math.min(40, player.state.lift + up * 6 * dt))
            if not clear(world, player, x, y, z, radius) then return end
        end
    end
    if move.x ~= 0 or move.z ~= 0 then player.yaw = math.atan2(-move.x, -move.z) end
    player.x, player.z, player.state.lift = x, z, y - ground
end

return Flight
