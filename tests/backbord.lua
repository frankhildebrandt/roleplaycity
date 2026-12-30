local Dressing = require("games.linden.editor.dressing")
local Fabrics = require("games.linden.character.fabrics")
local Look = require("games.linden.character.look")
local Ownership = require("games.linden.character.ownership")
local Picker = require("games.linden.editor.wardrobe_picker")
local Preview = require("games.linden.editor.preview")
local Style = require("games.linden.editor.style")

local groups = {
    {section = 16, slot = "costume", first = 26, last = 35, brand = "Dockfalte"},
    {section = 13, slot = "briefs", first = 34, last = 41, brand = "Luvkern"},
    {section = 14, slot = "stockings", first = 28, last = 35, brand = "Peilrippe"},
}

local function catalogue(look, group, owned)
    local section = Style[group.section]
    local picker = Picker.new(look, section[1], section.view, owned)
    picker:arrange("brands")
    for i, family in ipairs(picker.groups) do
        if family.brand == group.brand then
            assert(family.name == "Backbord")
            picker:filter(i)
            return picker
        end
    end
end

-- A shop trial may expose the legs in the mirror but never alter the source or grant another cut.
local function shop(body, group)
    local look = Look.neutral()
    look.body = body
    local source, slot = Look.encode(look), group.slot
    local owned = Ownership.initial(source)
    local picker = assert(catalogue(look, group))
    local preview = setmetatable({view = Style[group.section].view, zoom = 1}, Preview)
    assert(not catalogue(look, group, owned) and #picker.ids == group.last - group.first + 1)
    for id = group.first, group.last do
        picker:choose(id - group.first + 1)
        local draft = picker.draft
        assert(draft[slot] == id and Look.encode(look) == source)
        Dressing.set(draft, slot .. "Color", 128)
        Dressing.set(draft, slot .. "Print", 128)
        local code = Look.encode(draft)
        local copy = Look.decode(code)
        assert(copy.body == body and copy[slot] == id and Look.encode(copy) == code)
        local shown = Look.decode(preview:selection(draft, false))
        assert(shown[slot] == id and Look.encode(draft) == code)
        if slot == "briefs" then assert(shown.trousers == 8 and shown.stockings == 1) end
        if slot == "stockings" then assert(shown.shoes == 4 and shown.socks == 4) end
        local bought = Ownership.add(owned, draft)
        assert(Ownership.valid(bought) and not Ownership.has(owned, slot, id))
        local home = assert(catalogue(look, group, bought))
        assert(#home.ids == 1 and home.ids[1] == id)
    end
end

-- Keep the optional relief rig private and verify that covered legs never load it.
local loaded, bodies = {}, {"male", "female"}
local function library(path)
    assert(not loaded[path])
    loaded[path] = true
    return path
end
local env = setmetatable({Rig = {new = library}}, {__index = _G})
local Stockings = setfenv(assert(loadfile("games/linden/character/stockings.lua")), env)()

local function layer(look, lower, visible)
    local legs = lower ~= "covered" and {kind = 1} or nil
    local feet, count = {kind = 1}, 0
    local function add(name, texture, kind, color, shape, rig)
        assert(rig == "assets/characters/stockings-backbord-" .. bodies[look.body] .. ".glb")
        assert(texture == Fabrics.texture and kind == 15 and color == Fabrics.palette[look.stockingsColor])
        assert(name == "stockingBand" .. look.stockings and shape == look.build .. look.fitness)
        count = count + 1
        return {}
    end
    Stockings.fit(look, legs, feet, add, lower)
    assert(feet.kind == 16 and (not legs or legs.kind == 16 and legs.variant == feet.variant))
    assert(count == (visible and 1 or 0))
end

for body, name in ipairs(bodies) do
    for _, group in ipairs(groups) do shop(body, group) end
    local look = Look.neutral()
    look.body, look.stockingsColor, look.stockingsPrint = body, 81, 128
    for cut = 28, 35 do
        look.stockings, look.stockingsCuff, look.shoeCut = cut, 1, 1
        assert(Stockings.closedToe(cut) == (cut <= 31 or cut == 34))
        layer(look, "covered", false)
        look.briefs = 40
        layer(look, "briefs", false)
        if cut == 28 then assert(not loaded["assets/characters/stockings-backbord-" .. name .. ".glb"]) end
        look.briefs = 34
        layer(look, "briefs", true)
        look.briefs = 39
        layer(look, "briefs", cut == 29)
        look.briefs = 41
        layer(look, "briefs", cut ~= 30 and cut ~= 35)
        look.briefs = 34
        look.bottom, look.shorts = 1, 2
        layer(look, "bottom", true)
        look.shorts = 5
        layer(look, "bottom", cut == 28 or cut == 29 or cut == 32 or cut == 34)
        look.bottom, look.shorts = 6, 2
        layer(look, "bottom", cut == 29)
        look.costume = 34
        layer(look, "costume", true)
        look.costume = 32
        layer(look, "costume", true)
        look.swim, look.swimBottom = 14, 10
        layer(look, "swim", cut ~= 35)
        layer(look, "briefs", cut ~= 35)
        look.swimBottom = 1
        look.swim = 17
        layer(look, "swim", false)
        look.shoeCut = 14
        layer(look, "briefs", true)
        look.shoeCut = 12
        layer(look, "briefs", cut == 30 or cut == 31 or cut == 33 or cut == 35)
        look.shoeCut = 17
        layer(look, "briefs", cut == 30 or cut == 35)
        look.shoeCut = 58
        layer(look, "briefs", false)
        look.shoeCut, look.stockingsCuff = 2, 4
        layer(look, "briefs", cut == 28 or cut == 35)
    end
end

print("PASS Backbord | 26 cuts on both rigs, picker, preview, ownership, bare toes and hidden trims")
