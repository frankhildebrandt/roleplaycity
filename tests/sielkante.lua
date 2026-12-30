local Dressing = require("games.linden.editor.dressing")
local Look = require("games.linden.character.look")
local Ownership = require("games.linden.character.ownership")
local Picker = require("games.linden.editor.wardrobe_picker")
local Style = require("games.linden.editor.style")

local catalogue = {
    {"bottom", 10, "Satzkontor", 71, 76}, {"bottom", 10, "Gegenlitze", 77, 80},
    {"bottom", 10, "Rollensturz", 81, 84}, {"bottom", 10, "Kranlasche", 85, 90},
    {"bottom", 10, "Bogenhain", 91, 96}, {"shorts", 20, "Satzkontor", 10, 10},
    {"shorts", 20, "Rollensturz", 11, 11}, {"shorts", 20, "Kranlasche", 12, 12},
    {"shorts", 20, "Bogenhain", 13, 14}, {"shorts", 20, "Gegenlitze", 15, 15},
    {"swimBottom", 18, "Pegelzug", 16, 23},
}

-- The two historical layered bottoms have no standalone row in the trouser picker.
local function shop(body)
    local start = Look.neutral()
    start.body = body
    local source = Look.encode(start)
    local owned = Ownership.initial(source)
    local count = 0
    for _, row in ipairs(catalogue) do
        local slot, id, brand, first, last = unpack(row)
        local entry = Style[id]
        local picker = Picker.new(start, entry[1], entry.view)
        picker:arrange("brands")
        local group
        for i, section in ipairs(picker.groups) do
            if section.brand == brand then
                assert(not group)
                group = i
            end
        end
        picker:filter(assert(group, brand))
        assert(#picker.ids == last - first + 1)
        for i, choice in ipairs(picker.ids) do
            local cut = first + i - 1
            assert(choice == cut - (slot == "bottom" and 2 or 0))
            picker:choose(i)
            local dye, print = slot .. "Color", slot .. "Print"
            Dressing.set(picker.draft, dye, 128)
            Dressing.set(picker.draft, print, 127)
            local saved = Look.decode(Look.encode(picker.draft))
            assert(saved[slot] == cut and saved[dye] == 128 and saved[print] == 127)
            assert(not Ownership.has(owned, slot, cut))
            assert(not Ownership.accept(owned, start, saved, false, false))
            assert(Ownership.accept(owned, start, saved, false, true))
            owned = Ownership.add(owned, saved)
            assert(Ownership.valid(owned) and Ownership.accept(owned, start, saved, false, false))
            count = count + 1
        end
    end
    assert(count == 40 and Look.encode(start) == source)
end

-- Keep the original rashguard top and its dye when replacing just the lower half.
local function swim(body)
    for cut = 16, 23 do
        local look = Look.neutral()
        look.body, look.swim, look.swimColor, look.swimPrint = body, 15, 91, 3
        local owned = Ownership.initial(Look.encode(look))
        Dressing.set(look, "swimBottom", cut)
        Dressing.set(look, "swimBottomColor", 82)
        assert(look.swim == 1 and look.swimTop == 11 and look.swimBottom == cut)
        assert(look.swimTopColor == 91 and look.swimTopPrint == 3 and look.swimBottomColor == 82)
        assert(Ownership.has(owned, "swimBottom", 11) and not Ownership.has(owned, "swimBottom", cut))
    end
end

-- The below-knee jorts cover cycling shorts completely. Leggings still need their own mesh.
local function layers(body)
    local env = setmetatable({Rig = {new = function(path)
        return {path = path, part = function(_, name) return name end}
    end}}, {__index = _G})
    local bottoms = setfenv(assert(loadfile("games/linden/character/bottoms.lua")), env)()
    for cut = 10, 15 do
        for inner = 5, 7 do
            local look = Look.neutral()
            look.body, look.top = body, 18
            Dressing.set(look, "bottom", inner)
            Dressing.set(look, "shorts", cut)
            assert(look.bottom == inner and look.shorts == cut)
            local clothes, targets = {}, {}
            local function add(name, _, _, _, _, rig)
                assert(targets.backEase == 0.5 and targets.underShirt == 0.5)
                clothes[name] = rig.path
                return {}
            end
            local legs = bottoms.fit(look, add, {{}, worn = {}}, targets, {}, function() return "skin" end)
            assert(next(targets) == nil)
            assert(clothes["overShorts" .. cut]:find("bottoms-sielkante-", 1, true))
            local hidden = cut == 11 and inner == 7
            assert((clothes["bottom" .. inner] == nil) == hidden)
            if hidden then assert(legs.mesh == "overShortsLegs11") end
            Dressing.set(look, "bottom", 71)
            assert(look.shorts == 1 and look.bottom == 71)
        end
    end
end

for body = 1, 2 do
    shop(body)
    swim(body)
    layers(body)
end
print("PASS sielkante | 40 cuts, both rigs, shop, save codes, inventory, cycling and rashguard layers")
