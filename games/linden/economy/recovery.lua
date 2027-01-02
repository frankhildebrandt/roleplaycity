local Atlas = require("games.linden.island.atlas")
local Airfield = require("games.linden.klint.airport.airfield")
local Ladder = require("games.linden.walkways.ladder")
local Medics = require("games.linden.aid.medics")
local Needs = require("games.linden.economy.needs")
local Shore = require("games.linden.diving.shore")
local Levels = require("games.linden.levels")
local Numbers = require("games.linden.aid.litter.numbers")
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
    -- Nobody falls off a stretcher.
    if Numbers.lying(state) then return end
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

-- The countdown for the owner. With the clinic on duty a second number tells when getting up alone is possible, or a word
-- that the figure dies at the end.
function Recovery.countdown(player)
    local rest, faint = player.economy.rest, player.faint
    if faint and faint.doomed then return ("econ sleep %d doomed"):format(rest) end
    if not (faint and faint.served) then return "econ sleep " .. rest end
    return ("econ sleep %d %d"):format(rest, math.max(0, Needs.recovery - faint.lying))
end

-- Somebody who left while unconscious comes back to the same countdown. An older profile does not tell what caused it.
function Recovery.resume(player)
    local rest = player.economy.rest
    local faint = player.faint or {served = rest > Needs.recovery}
    faint.lying = faint.served and Needs.rescue - rest or 0
    player.faint = faint
end

-- Replicate only the existing prone pose. The countdown and its cause belong to the owner. It leaves the clinic time
-- to arrive if somebody there is on duty.
function Recovery.asleep(exchange, player, cause)
    local sim = exchange.sim
    player.faint = {cause = cause, served = Medics.ready(sim, player), lying = 0}
    if player.faint.served then
        player.economy.rest = Needs.rescue
        player.faint.doomed = exchange.fates:condemns(player, cause)
    end
    Recovery.collapse(exchange, player)
    player.economy.revision = Record.next(player.economy)
    if sim.profiles then sim.profiles:save(player) end
    exchange.send(player.id, Recovery.countdown(player))
end

function Recovery.awake(exchange, player)
    player.state.ragdoll, player.move = nil, nil
    if not Numbers.lying(player.state) then clearSpot(exchange.sim, player, player, player.state.floor) end
    if exchange.sim.profiles then exchange.sim.profiles:save(player) end
    exchange.send(player.id, "econ wake")
end

return Recovery
