local hurt = require("games.linden.influence.catalog").hurt.index

-- A dance is a gesture that loops. The gestures end at twelve, the dances may fill the range up to the last
-- ID.
local Dance = {first = 13, last = 4095, swift = 1.5}

function Dance.is(emote)
    return emote ~= nil and emote >= Dance.first
end

-- The dance a player performs at the moment.
function Dance.current(state)
    return Dance.is(state.emote) and (state.wave or 0) > 0 and state.emote or nil
end

-- A step needs both hands and both feet.
local function able(player)
    local s = player.state
    return not (s.sitting or s.car or s.bed or s.carry or s.device or s.activity or s.ragdoll or s.lift or s.climb or s.depth or s.cuffs)
        and not (s.weapon or s.aim or player.attack or player.call or player.flight or player.wading)
        and (s.remaining or 0) <= 0 and s.influence ~= hurt and (player.wounds or 0) == 0
        and not (player.economy and (player.economy.rest or 0) > 0)
end

local function moving(move)
    return move and (move.x ~= 0 or move.z ~= 0)
end

-- A dance begins on the spot.
function Dance.available(player, move)
    return (player.speed or 0) < 0.05 and not moving(move or player.move) and able(player)
end

-- It goes on while the dancer travels across the floor. Jogging and running end it.
function Dance.lasts(player, move)
    move = move or player.move
    return (player.speed or 0) < Dance.swift and not (moving(move) and (move.run or move.control)) and able(player)
end

return Dance
