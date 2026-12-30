local Dressing = require("games.linden.editor.dressing")
local Game = require("games.linden")
local Look = require("games.linden.character.look")
local Holdings = require("tests.holdings")
local Picker = require("games.linden.editor.wardrobe_picker")
local Roles = require("games.linden.editor.roles")
local Simulation = require("engine.simulation")
local Style = require("games.linden.editor.style")

-- Count a ring or bracelet once, regardless of which finger or wrist wears it.
local cuts = {
    top = {68, 97}, vest = {13, 18}, coat = {120, 145}, trouserCut = {71, 96},
    shorts = {10, 15}, swimBottom = {16, 23}, shoePair = {165, 192}, costume = {26, 35},
    briefs = {34, 41}, stockingLength = {28, 35}, headwear = {38, 49}, mask = {22, 27},
    armwear = {35, 40}, belt = {31, 32}, eyewear = {46, 51}, neck = {13, 16},
    wristL = {13, 16}, ringL1 = {13, 16},
}

-- Follow the shop picker rather than relying on the order of the stored cut numbers.
local function browse(p, original, section, entry, range, collected)
    local picker = Picker.new(Look.decode(original), entry, section.view)
    local seen, count = {}, 0
    for group, family in ipairs(picker.groups) do
        picker:filter(group)
        for i, id in ipairs(family.ids) do
            local field, cut = Dressing.slot(entry[1], id)
            if cut >= range[1] and cut <= range[2] then
                local label = field .. cut
                assert(not seen[cut], label)
                seen[cut], count = true, count + 1
                picker:choose(i)
                assert(picker.draft[field] == cut and picker:chosen() == id, label)
                local code = Look.encode(picker.draft)
                assert(Look.valid(code) and Look.decode(code)[field] == cut, label)
                if not collected then
                    assert(p.state.look == original and not Holdings.has(p.closet, field, cut), label)
                    assert(not Game.characters.equip(p, code), label)
                    assert(Holdings.wear(p, code), label)
                    local saved = Game.characters.parse(Game.characters.packet(p, "saved"))
                    assert(saved.code == code and Holdings.has(p.closet, field, cut), label)
                end
                assert(Game.characters.equip(p, original) and Game.characters.equip(p, code), label)
                assert(Game.characters.equip(p, original), label)
            end
        end
    end
    assert(count == range[2] - range[1] + 1, entry[1])
    return count
end

local function collection(p, original, collected)
    local count = 0
    for _, section in ipairs(Style) do
        for _, entry in ipairs(section) do
            local range = cuts[entry[1]]
            if range then count = count + browse(p, original, section, entry, range, collected) end
        end
    end
    assert(count == 200 and p.state.look == original)
end

-- Restore one accumulated wardrobe per body, then wear all purchases away from the shop.
for body = 1, 2 do
    local sim = Simulation.new(Game)
    local look = Look.neutral()
    look.body = body
    local code = Look.encode(look)
    local p = assert(sim:join(1, "Local"))
    assert(Holdings.start(sim, p, "start 29 " .. code .. " Mika West") == "saved")
    p = sim.players[1]
    local cash, bank = p.economy.cash, p.economy.bank
    collection(p, code)
    assert(p.economy.cash == cash and p.economy.bank == bank)
    local restored = Game.spawn(2, "Local")
    assert(Game.profile.restore(sim.world, restored, {}, assert(Game.profile.encode(p)), Game.radius))
    assert(Holdings.same(restored.closet, p.closet))
    collection(restored, code, true)
    for _, id in ipairs(Roles.groups[4].ids) do
        local role = Look.encode(Roles.fit(look, id))
        assert(Holdings.wear(p, role), Roles.labels[id])
        assert(Game.characters.parse(Game.characters.packet(p, "saved")).code == role)
    end
end
print("PASS Herren | 200 cuts on both rigs, shop, wardrobe, restored profiles and complete outfits")
