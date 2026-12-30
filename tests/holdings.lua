local Closet = require("games.linden.closet")
local Kinds = require("games.linden.closet.kinds")
local Look = require("games.linden.character.look")
local Piece = require("games.linden.closet.piece")

-- Ask in tests whether a closet holds a cut or a colour, and stock it with everything a look shows.
local Holdings = {initial = Closet.from}

-- Bare skin and the way a piece is worn never need an entry.
function Holdings.has(closet, field, value)
    local kind = Kinds.byField[field]
    if not kind then return Kinds.garment(field) end
    for _, place in ipairs(kind.places) do
        if place == field then
            if Kinds.free(kind, value) then return true end
            field = kind.key
        end
    end
    for _, piece in ipairs(closet) do
        local _, fields = Piece.decode(piece.content)
        if fields[field] == value then return true end
    end
    return false
end

function Holdings.valid(closet)
    local copy = Closet.decode(Closet.encode(closet))
    return copy ~= nil and #copy == #closet
end

function Holdings.same(first, second)
    return Closet.encode(first) == Closet.encode(second)
end

function Holdings.add(closet, look)
    for _, piece in ipairs(Closet.from(Look.encode(look))) do
        if not Closet.owns(closet, piece.content) then closet = Closet.with(closet, piece) end
    end
    return closet
end

function Holdings.accept(closet, before, after, salon)
    return Closet.accepts(closet, before, after, salon)
end

-- Bring home a complete outfit and put it on.
function Holdings.wear(player, code)
    player.closet = Holdings.add(player.closet, Look.decode(code))
    return require("games.linden.character.service").equip(player, code)
end

-- The same person in the first plain clothes a new character may choose.
function Holdings.basic(code)
    local look = Look.decode(code)
    return Look.encode(require("games.linden.closet.basics").dress(look, function() return 1 end))
end

-- Register with a plain outfit, then continue as an old customer who already wears this look.
function Holdings.start(sim, player, request)
    local before, code, after = request:match("^(%a+ %d%d )(%S+)( .+)$")
    local status = sim.game.characters.request(sim, player, before .. Holdings.basic(code) .. after)
    if status == "saved" then
        local fresh = sim.players[player.id]
        fresh.state.look, fresh.closet = code, Closet.from(code)
    end
    return status
end

return Holdings
