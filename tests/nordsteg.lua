local Closure = require("games.linden.editor.coat_closure")
local Coats = require("games.linden.character.coats")
local Dressing = require("games.linden.editor.dressing")
local Length = require("games.linden.character.armwear.length")
local Look = require("games.linden.character.look")
local Outfit = require("games.linden.character.outfit")
local Ownership = require("games.linden.character.ownership")
local Picker = require("games.linden.editor.wardrobe_picker")
local Style = require("games.linden.editor.style")

require("tests.nordsteg_profiles")

local lines = {
    Spillholz = {120, 124}, Pechdraht = {125, 129}, Klangbeton = {130, 134},
    Kreidehaus = {135, 140}, Steinkamm = {141, 145},
}
local zips = {[122] = true, [124] = true, [125] = true, [126] = true, [127] = true,
              [131] = true, [132] = true, [133] = true, [134] = true, [143] = true, [144] = true, [145] = true}
local lengths = {[120] = 1.32, [124] = 0.82, [128] = 0.68, [133] = 1.32, [137] = 1.32}

local section
for _, entry in ipairs(Style) do
    if entry[1][1] == "coat" then section = entry end
end

-- Toggle the editor's shortcut on the worn layer and round-trip both positions.
local function fastening(look, cut)
    local pattern, slot, id = Outfit.fastening(look)
    assert(slot == "coat" and id == cut and not Coats.closed[cut])
    local original = Look.encode(look)
    local editor = {draft = look, set = function(self, key, value) Dressing.set(self.draft, key, value) end}
    Closure.toggle(editor)
    if cut == 128 or cut == 139 then
        assert(not pattern and not Closure.label(look) and Look.encode(look) == original)
        return
    end
    assert(pattern.zip == zips[cut] and (pattern.diagonal or false) == (cut == 127 or cut == 133))
    assert(pattern[1] < pattern[2] and look.coatClosure == 2)
    assert(Look.decode(Look.encode(look)).coatClosure == 2)
    Closure.toggle(editor)
    assert(Look.encode(look) == original)
end

-- The wardrobe must contain the selected article and no other cut from the new range.
local function grant(look, trial, owned, brand)
    local cut = trial.coat
    assert(not Ownership.accept(owned, look, trial, false, false))
    assert(Ownership.accept(owned, look, trial, false, true))
    local added = Ownership.add(owned, trial)
    assert(Ownership.valid(added) and Ownership.accept(added, look, trial, false, false))
    local wardrobe = Picker.new(look, section[1], section.view, added)
    wardrobe:arrange("brands")
    local count = 0
    for _, group in ipairs(wardrobe.groups) do
        if lines[group.brand] then
            assert(group.brand == brand and #group.ids == 1 and group.ids[1] == cut)
            count = count + 1
        end
    end
    assert(count == 1)
end

for body = 1, 2 do
    local look = Look.neutral()
    look.body, look.outfit, look.trousers, look.top = body, 8, 3, 20
    look.coatColor, look.coatPrint = 30, 82
    local code, owned = Look.encode(look), Ownership.add(nil, look)
    local shop = Picker.new(look, section[1], section.view)
    shop:arrange("brands")
    local seen = {}
    for i, group in ipairs(shop.groups) do
        local range = lines[group.brand]
        if range then
            shop:filter(i)
            assert(#shop.ids == range[2] - range[1] + 1)
            for index, cut in ipairs(shop.ids) do
                assert(cut == range[1] + index - 1 and not seen[cut])
                seen[cut] = true
                shop:choose(index)
                local trial = shop.draft
                assert(trial.coat == cut and trial.top == 20 and trial.coatColor == 30 and trial.coatPrint == 82)
                for _, side in ipairs({-1, 1}) do assert(Length(trial, side) == (lengths[cut] or 1.86)) end
                fastening(trial, cut)
                grant(look, trial, owned, group.brand)
                assert(Look.encode(look) == code)
            end
        end
    end
    for cut = 120, 145 do assert(seen[cut], cut) end
end
print("PASS Nordsteg | five brands, 52 fittings, sleeve lengths, closures and individual grants")
