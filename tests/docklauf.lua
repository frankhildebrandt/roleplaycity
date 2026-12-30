local Dressing = require("games.linden.editor.dressing")
local Footwear = require("games.linden.character.footwear")
local Game = require("games.linden")
local Look = require("games.linden.character.look")
local Holdings = require("tests.holdings")
local Picker = require("games.linden.editor.wardrobe_picker")
local Simulation = require("engine.simulation")
local Style = require("games.linden.editor.style")
local models = require("games.linden.brands.collections").shoes.models

local brands = {
    {"Kordt & Venn", 165, 170}, {"Risslaut", 171, 174}, {"Kippbeton", 175, 179},
    {"Gusskai", 180, 184}, {"Ulenruh", 185, 188}, {"Kielfalte", 189, 192},
}

local function byBrand(look, brand)
    local section = Style[4]
    local picker = Picker.new(look, section[1], section.view)
    picker:arrange("brands")
    for i, group in ipairs(picker.groups) do
        if group.brand == brand then
            picker:filter(i)
            return picker
        end
    end
end

-- Start with the last Kaje pair and keep it while collecting all the others.
local function fitting(body)
    local look = Look.neutral()
    look.body = body
    Dressing.set(look, "shoeCut", 164)
    local code = Look.encode(look)
    local sim = Simulation.new(Game)
    local player = assert(sim:join(1, "Local"))
    assert(Holdings.start(sim, player, "start 29 " .. code .. " Mika West") == "saved")
    player = sim.players[1]
    for _, line in ipairs(brands) do
        local brand, first, last = unpack(line)
        local shop = assert(byBrand(look, brand))
        assert(#shop.ids == last - first + 1)
        for cut = first, last do
            local index = cut - first + 1
            assert(shop.ids[index] == cut + 3 and shop.catalogue.labels[cut + 3] == Footwear.names[cut])
            shop:choose(index)
            local draft = shop.draft
            assert(draft.shoes == 4 and draft.shoeCut == cut and Look.encode(look) == code)
            Dressing.set(draft, "shoeColor", 128)
            Dressing.set(draft, "shoeAccent", 127)
            local trial = Look.encode(draft)
            local saved = Look.decode(trial)
            assert(saved.shoeCut == cut and saved.shoeColor == 128 and saved.shoeAccent == 127)
            assert(not Game.characters.equip(player, trial))
            assert(Holdings.wear(player, trial))
            local packet = Game.characters.parse(Game.characters.packet(player, "saved"))
            assert(packet.code == trial and Holdings.has(player.closet, "shoeCut", cut))
            assert(Game.characters.equip(player, code) and Game.characters.equip(player, trial))
        end
    end
    local record = assert(Game.profile.encode(player))
    local restored = Game.spawn(2, "Local")
    assert(Game.profile.restore(sim.world, restored, {}, record, Game.radius))
    assert(restored.state.look == player.state.look and Holdings.same(restored.closet, player.closet))
    assert(Look.decode(restored.state.look).shoeCut == 192)
    for cut = 164, 192 do assert(Holdings.has(restored.closet, "shoeCut", cut)) end
end

for cut, item in pairs(models) do
    assert((item.pack == "docklauf") == (cut >= 165 and cut <= 192), cut)
end
for body = 1, 2 do fitting(body) end
print("PASS Docklauf | six brands, 28 pairs, both rigs, two dyes, shop and restored wardrobe through slot 192")
