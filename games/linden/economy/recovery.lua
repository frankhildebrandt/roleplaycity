local Atlas = require("games.linden.island.atlas")
local Airfield = require("games.linden.klint.airport.airfield")
local Ladder = require("games.linden.walkways.ladder")
local Shore = require("games.linden.diving.shore")
local Levels = require("games.linden.levels")
local Rest = require("games.linden.rest")
local Seats = require("games.linden.seats")
local place = require("games.linden.character.position")
local Record = require("games.linden.economy.record")
local Recovery = {}

-- Reuse the profile's supported-floor and obstacle checks when an exit is occupied or obstructed.
local function clearSpot(sim, player, spot, floor)
    local others = {}
    for id, other in pairs(sim.players) do
        if other ~= player then others[id] = other end
    end
    if place(sim.world, player, others, floor, spot, nil, sim.game.radius) then return end
    if Airfield.contains(spot.x, spot.z) then return end
    local fallback = Atlas.fallback(spot, sim.game.spawn(player.id, player.name))
    place(sim.world, player, others, 0, fallback, nil, sim.game.radius)
end

local function release(sim, player)
    local world, state = sim.world, player.state
    if player.flight then require("games.linden.admin.flight").land(sim, player, true) end
    if world.props then world.props:leave(player) end
    if state.depth or player.wading then
        Shore.rescue(world, player, sim.game.radius)
    elseif state.car then
        world.vehicles:leave(player)
        clearSpot(sim, player, player, 0)
    elseif state.climb then
        local spot, floor = Ladder.exit(state)
        Ladder.clear(player)
        clearSpot(sim, player, spot, floor)
    elseif state.bed or state.sitting then
        local spot = player.standing
        if state.bed and Rest.use(world, player, sim.players) then return end
        if state.sitting and Seats.stand(player, Levels.view(world, state.floor), sim.players, sim.game.radius) then return end
        player.standing, player.seatObject, state.sitting, state.bed = nil, nil, false, nil
        clearSpot(sim, player, spot, state.floor)
    end
end

-- Leave every call, vehicle, seat and load behind and drop to the ground.
function Recovery.collapse(exchange, player)
    local state = player.state
    exchange:interrupt(player)
    release(exchange.sim, player)
    state.activity, state.remaining, state.emote, state.wave = nil, nil, nil, 0
    state.device, player.device, player.move, player.speed = nil, nil, nil, 0
    state.lift, player.vertical, player.down, state.impact, state.ragdoll = nil, nil, nil, nil, true
end

-- Replicate only the existing prone pose. The countdown and its cause belong to the owner.
function Recovery.asleep(exchange, player)
    local sim = exchange.sim
    Recovery.collapse(exchange, player)
    player.economy.revision = Record.next(player.economy)
    if sim.profiles then sim.profiles:save(player) end
    exchange.send(player.id, "econ sleep " .. player.economy.rest)
end

function Recovery.awake(exchange, player)
    player.state.ragdoll, player.move = nil, nil
    clearSpot(exchange.sim, player, player, player.state.floor)
    if exchange.sim.profiles then exchange.sim.profiles:save(player) end
    exchange.send(player.id, "econ wake")
end

return Recovery
