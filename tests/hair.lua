local Game = require("games.linden")
local Hair = require("games.linden.character.hair_catalog")
local Look = require("games.linden.character.look")
local Ownership = require("games.linden.character.ownership")
local Save = require("games.linden.character.save")
local Protocol = require("engine.protocol")
local Simulation = require("engine.simulation")
local symbols = require("games.linden.symbols")

-- Codes captured before extending the catalogue must survive loading and saving without migration.
local original = "d0s2070VVVVVVOOOOOJF0000002e0"
local old = Look.decode(original)
assert(old.body == 2 and old.hair == 11 and old.freckles == 5)
assert(old.trousers == 4 and old.lipstick == 6 and old.ringR5 == 3)
assert(Look.encode(old) == original and Look.encode(Look.neutral()) == "C002070VVVVVVOOOOOJ0000000000")

local sim = Simulation.new(Game)
local player = sim:join(1, "Mika")
player.created, player.characterName, player.characterAge = true, "Mika Mai", 31
player.wardrobe = Ownership.initial(original)
local labels, assets = {}, {}
assert(#Hair.cuts == Look.limits.hair and #Hair.cuts == 71)
for id, cut in ipairs(Hair.cuts) do
    assert(not labels[cut[1]] and Hair.lengths[cut[2]] and Hair.styles[cut[3]])
    labels[cut[1]] = true
    if id > 11 then
        assert(cut[4]:match("^[a-z]+$") and not assets[cut[4]])
        assets[cut[4]] = true
    end
    for body = 1, 2 do
        local draft = Look.decode(original)
        draft.body, draft.hair = body, id
        assert(Ownership.accept(player.wardrobe, old, draft, true, false))
        if id ~= old.hair then
            assert(not Ownership.accept(player.wardrobe, old, draft, false, true))
        end
        for spots = 1, 5 do
            draft.freckles = spots
            local code = Look.encode(draft)
            assert(#code == (id <= 11 and 29 or 30) and Look.size(code) == body)
            local read = Look.decode(code)
            assert(read.hair == id and read.freckles == spots and Look.encode(read) == code)
            player.state.look = code
            local packet = Game.state.encode(player.state)
            assert(#packet <= Protocol.stateLimit and Game.state.decode(packet).look == code)
            assert(not Look.valid(code:sub(1, -2)) and not Look.valid(code .. "0"))
        end
        local other = Game.spawn(1, player.name)
        assert(Save.restore(sim.world, other, {}, assert(Save.encode(player)), Game.radius))
        assert(other.state.look == player.state.look and other.wardrobe == player.wardrobe)
    end
end

-- Reject every unassigned escape and suffix, including truncated extensions.
for i = 55, 63 do
    local prefix = original:sub(1, 2) .. symbols[i] .. original:sub(4)
    assert(not Look.valid(prefix))
    for j = 0, 63 do
        assert(Look.valid(prefix .. symbols[j]) == (i < 60 and j < 60))
    end
end
