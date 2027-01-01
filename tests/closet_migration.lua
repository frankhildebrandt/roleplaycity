local Kit = require("tests.luggage")
local Closet = require("games.linden.closet")
local Economy = require("games.linden.economy.record")
local Game = require("games.linden")
local Ink = require("games.linden.tattoos.codec")
local Look = require("games.linden.character.look")
local Piece = require("games.linden.closet.piece")
local Simulation = require("engine.simulation")
local legacy = require("tests.legacy")

local sim = Simulation.new(Game)
local world = setmetatable({roster = {check = function() end}}, {__index = sim.world})

local function restore(record)
    local player = Game.spawn(2, "Mika")
    assert(Game.profile.restore(world, player, {}, record, Game.radius))
    return player
end

-- Collect what a look shows, so it can be compared with the entries of a closet.
local function worn(code)
    local pieces, count = {}, 0
    Piece.each(Look.decode(code), function(_, _, content)
        if content and not pieces[content] then pieces[content], count = true, count + 1 end
    end)
    return pieces, count
end

-- An older save keeps its look letter by letter and turns nothing but the worn clothes into pieces.
local function upgrade(look, duty)
    local player = Game.spawn(1, "Mika")
    player.created, player.characterName, player.characterAge = true, "Mika West", 33
    player.state.look, player.state.duty, player.state.walk = Look.encode(look), duty, 4
    player.economy.cash, player.economy.bank, player.economy.pocket = 1234, 56789, Kit.fill("pocket", {apple = 2})
    Kit.pack(player.economy, {water = 1})
    player.ink = Ink.encode({Ink.default()})
    local current = assert(Game.profile.encode(player))
    for version = 1, 6 do
        local old = restore(legacy(current, version))
        assert(old.state.look == player.state.look and old.characterName == player.characterName)
        assert(version < 3 or old.state.duty == duty)
        assert(version < 4 or old.ink == player.ink)
        assert(version < 5 or Economy.encode(old.economy) == Economy.encode(player.economy))
        local pieces, count = worn(player.state.look)
        assert(#old.closet == count)
        for _, piece in ipairs(old.closet) do assert(pieces[piece.content] and piece.maker == "-") end

        -- The next save has the new format. From then on nothing is thrown away again.
        old.closet = Closet.with(old.closet, {content = "001", maker = "havn", name = "Neu gekauft"})
        local saved = assert(Game.profile.encode(old))
        assert(saved:match("^linden7 "))
        local again = restore(saved)
        assert(Closet.encode(again.closet) == Closet.encode(old.closet) and again.state.look == old.state.look)
        assert(Game.profile.encode(again) == saved)
        assert(not Game.profile.restore(world, Game.spawn(2, "Mika"), {}, saved .. "001 - \n", Game.radius))
    end
end

for body = 1, 2 do
    local look = Look.neutral()
    look.body = body
    upgrade(look)
    look.outfit, look.trousers, look.ringL1, look.ringR3, look.earL = 2, 3, 4, 4, 2
    upgrade(look, 2)
    look.outfit, look.trousers, look.coat, look.top, look.coatClosure, look.bottom = 8, 8, 79, 23, 2, 30
    look.shoes, look.shoeCut, look.headwear, look.neck = 4, 40, 20, 9
    upgrade(look)
end
print("PASS closet migration | six older formats, private outfit under a uniform, exactly once")
