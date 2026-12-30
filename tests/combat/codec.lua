local Codec = require("games.linden.combat.codec")
local Game = require("games.linden")
local Goods = require("games.linden.economy.goods")
local Weapons = require("games.linden.combat.weapons")
local look = Game.spawn(1, "Nora").state.look

for _, weapon in ipairs(Weapons) do
    local good = assert(Goods[weapon.id], weapon.id .. " needs an article")
    assert(good.price > 0 and good.kind and not good.stack and not good.seconds and not good.food)
end

-- A weapon coexists with an effect, an attack and duty clothes. The slope survives within half a step.
for index, weapon in ipairs(Weapons) do
    for _, influence in ipairs({0, 6}) do
        for _, activity in ipairs({0, 6, 7}) do
            for slope = -Codec.steepest, Codec.steepest, 0.05 do
                local state = {floor = 1, mode = 2, wave = 0, look = look, duty = 3, walk = 4, weapon = index, aim = slope,
                               influence = influence > 0 and influence or nil, activity = activity > 0 and activity or nil,
                               remaining = activity > 0 and weapon.strike[1] or nil}
                local copy = assert(Game.state.decode(Game.state.encode(state)))
                assert(copy.weapon == index and math.abs(copy.aim - slope) <= Codec.steepest / 60 + 1e-6)
                assert(copy.influence == state.influence and copy.activity == state.activity and copy.duty == 3 and copy.walk == 4)
                assert((copy.remaining or 0) + 1e-9 >= (state.remaining or 0))
            end
        end
    end
end

local lowered = Game.state.encode({floor = 0, mode = 1, wave = 0, look = look, weapon = 1})
assert(lowered == "000" .. look .. ":000000000010" and not Game.state.decode(lowered).aim)
assert(Game.state.encode({floor = 0, mode = 1, wave = 0, look = look}) == "000" .. look)
for _, tail in ipairs({":000000000000", ":000000000050", ":00000000001", ":0000000000100", ":00000000071_"}) do
    assert(not Game.state.decode("000" .. look .. tail), "Accepted " .. tail)
end
