local Game = require("games.linden")
local Simulation = require("engine.simulation")
local Characters = Game.characters
local Economy = require("games.linden.economy.record")
local Look = require("games.linden.character.look")
local Outfit = require("games.linden.character.outfit")
local Ownership = require("games.linden.character.ownership")
local Preview = require("games.linden.editor.preview")
local Dressing = require("games.linden.editor.dressing")
local Atlas = require("games.linden.island.atlas")

local sim = Simulation.new(Game)
require("tests.mask_profiles")(Game, sim.world)
local look = Look.neutral()
local player = assert(sim:join(1, "Mika"))
assert(Characters.request(sim, player, "start 30 " .. Look.encode(look) .. " Mika Sturm") == "saved")
player = sim.players[1]
local balance = assert(Economy.encode(player.economy))
local x, z = player.x, player.z

local function change(status)
    sim.tick = sim.tick + 10
    assert(Characters.request(sim, player, "ch:" .. Look.encode(look)) == status)
    assert(Economy.encode(player.economy) == balance)
end

-- Failed purchases cannot grant an item. Every confirmed cut is independently wearable at home.
for mask = 5, Look.limits.mask do
    local before, owned = player.state.look, player.wardrobe
    Dressing.set(look, "mask", mask)
    assert(not Ownership.has(owned, "mask", mask))
    change("denied")
    look.eyewear, look.headwear, look.hatColor = 38+mask%4, 26+mask%7, 97+mask
    local origin = Atlas.targets.wind.origin
    local angle = math.rad(origin.yaw)
    player.x, player.z = origin.x - math.sin(angle)*3, origin.z - math.cos(angle)*3
    sim.profiles = {save = function() return false end}
    change("error")
    assert(player.state.look == before and player.wardrobe == owned)
    sim.profiles = nil
    change("saved")
    local copy = assert(Characters.parse(Characters.packet(player, "saved")))
    assert(copy.code == Look.encode(look) and copy.owned == player.wardrobe)
    for _, key in ipairs({"mask", "eyewear", "headwear", "hatColor"}) do
        assert(Ownership.has(copy.owned, key, look[key]))
    end
    player.x, player.z = x, z
    Dressing.set(look, "mask", 1)
    change("saved")
    local removed = Look.decode(player.state.look)
    assert(removed.mask == 1 and removed.headwear == look.headwear and removed.eyewear == look.eyewear)
    Dressing.set(look, "mask", mask)
    change("saved")
    assert(player.wardrobe == copy.owned and player.state.look == copy.code)
end

local record = assert(Game.profile.encode(player))
assert(#record <= require("engine.profiles").limit)
local restored = Game.spawn(2, "Mika")
assert(Game.profile.restore(sim.world, restored, {}, record, Game.radius))
assert(restored.wardrobe == player.wardrobe and restored.state.look == player.state.look)
for id = 5, Look.limits.mask do assert(Ownership.has(restored.wardrobe, "mask", id)) end
for id = 26, 32 do assert(Ownership.has(restored.wardrobe, "headwear", id)) end
for id = 38, 41 do assert(Ownership.has(restored.wardrobe, "eyewear", id)) end

-- Face closeups lift a costume temporarily. Full-body mode keeps its head in place.
local preview = setmetatable({zoom = 1}, Preview)
for _, pair in ipairs({{12, 1}, {17, 1}, {18, 1}, {19, 1}, {1, 3}, {1, 4}, {1, 5}}) do
    look.costume, look.mascotHead = unpack(pair)
    local saved = Look.encode(look)
    assert(Outfit.masked(look))
    preview.view = "mask"
    local detail = Look.decode(preview:selection(look))
    assert(preview.notice and not Outfit.masked(detail) and detail.mask == look.mask)
    assert(detail.headwear == look.headwear and detail.eyewear == look.eyewear)
    preview.view = "full"
    assert(preview:selection(look) == saved and Look.encode(look) == saved)
end
print(("%d masks, seven hats, four frames, %d-byte profile, unchanged balance"):format(Look.limits.mask-4, #record))
