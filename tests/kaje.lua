if arg and arg[3] == "poses" then return require("tests.kaje_poses") end

local Dressing = require("games.linden.editor.dressing")
local Look = require("games.linden.character.look")
local Holdings = require("tests.holdings")
local Picker = require("games.linden.editor.wardrobe_picker")
local Style = require("games.linden.editor.style")

local catalogue = {
    {"bottom", 10, 65, 70}, {"shorts", 20, 9, 9}, {"skirt", 22, 24, 24},
    {"swimBottom", 18, 15, 15}, {"shoeCut", 4, 158, 164},
}

-- Start with a player who owns the old rashguard pair. Its mesh 15 is unrelated to slot 15.
local function previous(body)
    local look = Look.neutral()
    look.body, look.swim = body, 15
    local owned = Holdings.initial(Look.encode(look))
    assert(Holdings.has(owned, "swimTop", 11) and Holdings.has(owned, "swimBottom", 11))
    assert(not Holdings.has(owned, "swimBottom", 15))
    Dressing.set(look, "swimBottom", 15)
    assert(look.swim == 1 and look.swimTop == 11 and look.swimBottom == 15)
    assert(not Holdings.has(Holdings.initial(Look.encode(look)), "swimBottom", 11))
end

local function filtered(look, section, brand)
    local picker = Picker.new(look, section[1], section.view)
    picker:arrange("brands")
    for i, group in ipairs(picker.groups) do
        if group.brand == brand then
            picker:filter(i)
            return picker
        end
    end
end

-- Try every new model and both dye fields in the shop, then select only the acquired ones at home.
local function shop(body)
    local start = Look.neutral()
    start.body = body
    local code = Look.encode(start)
    local owned = Holdings.initial(code)
    for _, row in ipairs(catalogue) do
        local slot, id, first, last = unpack(row)
        local shoe = slot == "shoeCut"
        local brand = shoe and "Rostblüte" or "Kantwasser"
        local picker = assert(filtered(start, Style[id], brand))
        assert(#picker.ids == last - first + 1)
        for cut = first, last do
            local index = cut - first + 1
            picker:choose(index)
            local draft = picker.draft
            Dressing.set(draft, shoe and "shoeColor" or slot .. "Color", 128)
            Dressing.set(draft, shoe and "shoeAccent" or slot .. "Print", 128)
            assert(Look.encode(start) == code and draft[slot] == cut)
            local saved = Look.decode(Look.encode(draft))
            assert(saved[slot] == cut and not Holdings.has(owned, slot, cut))
            assert(not Holdings.accept(owned, start, saved))
            owned = Holdings.add(owned, saved)
            assert(Holdings.valid(owned) and Holdings.accept(owned, start, saved))
        end
    end
end

-- Keep the optional fitted layer under the trunks, then replace both with a kilt or long trousers.
local function ring(body)
    local look = Look.neutral()
    look.body = body
    for inner = 5, 7 do
        Dressing.set(look, "bottom", inner)
        Dressing.set(look, "shorts", 9)
        assert(look.bottom == inner and look.shorts == 9)
        Dressing.set(look, "skirt", 24)
        assert(look.bottom == 1 and look.shorts == 1 and look.skirt == 24)
        Dressing.set(look, "bottom", 65 + inner - 5)
        assert(look.skirt == 1 and look.bottom == 65 + inner - 5)
    end
end

for body = 1, 2 do
    previous(body)
    shop(body)
    ring(body)
end
print("PASS kaje | 16 cuts, both rigs, legacy swim pair, separate layers, fitting and inventory")
