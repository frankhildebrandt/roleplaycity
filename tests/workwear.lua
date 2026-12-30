local Dressing = require("games.linden.editor.dressing")
local Game = require("games.linden")
local Look = require("games.linden.character.look")
local Ownership = require("games.linden.character.ownership")
local Picker = require("games.linden.editor.wardrobe_picker")
local Simulation = require("engine.simulation")
local Style = require("games.linden.editor.style")
local Venues = require("games.linden.island.venues")

local groups = {
    {section = 10, slot = "bottom", first = 61, last = 64, brand = "Gassenlot"},
    {section = 20, slot = "shorts", first = 4, last = 6, brand = "Halbflut"},
    {section = 20, slot = "shorts", first = 7, last = 8, brand = "Saumsprung"},
    {section = 22, slot = "skirt", first = 22, last = 23, brand = "Saumsprung"},
    {section = 12, slot = "bra", first = 27, last = 27, brand = "Fadengang"},
    {section = 13, slot = "briefs", first = 33, last = 33, brand = "Fadengang"},
    {section = 14, slot = "stockings", first = 27, last = 27, brand = "Fadengang"},
    {section = 4, slot = "shoeCut", first = 155, last = 157, brand = "Rinnensteg"},
    {section = 16, slot = "costume", first = 20, last = 23, brand = "Werksiel"},
    {section = 8, slot = "top", first = 63, last = 64, brand = "Faltensteg"},
    {section = 9, slot = "coat", first = 111, last = 113, brand = "Faltensteg"},
    {section = 11, slot = "dress", first = 56, last = 56, brand = "Faltensteg"},
    {section = 16, slot = "costume", first = 24, last = 24, brand = "Faltensteg"},
    {section = 21, slot = "vest", first = 11, last = 12, brand = "Faltensteg"},
}

-- A saved two-layer purchase must never turn into the new overshort with the same mesh suffix.
for _, pair in ipairs({{4, 2}, {17, 3}}) do
    local old = Look.neutral()
    old.bottom = pair[1]
    local owned = Ownership.initial(Look.encode(old))
    assert(Ownership.has(owned, "shorts", pair[2]))
    for cut = 4, 8 do assert(not Ownership.has(owned, "shorts", cut)) end
end

local function shop()
    for _, site in ipairs(Venues) do
        if site.service == "shop" then
            local o = site.origin
            return o.x - 3 * math.sin(math.rad(o.yaw)), o.z - 3 * math.cos(math.rad(o.yaw))
        end
    end
    error("No clothing shop")
end

local function catalogue(look, group, owned)
    local section = Style[group.section]
    local picker = Picker.new(look, section[1], section.view, owned)
    picker:arrange("brands")
    for i, family in ipairs(picker.groups) do
        if family.brand == group.brand then
            picker:filter(i)
            return picker
        end
    end
end

-- Removing a suit or a pair of shorts restores the player's individual layers and dyes.
local function layers(body)
    local look = Look.neutral()
    look.body = body
    Dressing.set(look, "top", 11)
    Dressing.set(look, "gloves", 3)
    Dressing.set(look, "shoeCut", 13)
    Dressing.set(look, "bottomColor", 71)
    Dressing.set(look, "shortsColor", 27)
    for short = 4, 8 do
        for inner = 5, 7 do
            Dressing.set(look, "bottom", inner)
            Dressing.set(look, "shorts", short)
            assert(look.bottom == inner and look.shorts == short)
            local layered = Look.encode(look)
            for cut = 20, 24 do
                Dressing.set(look, "costume", cut)
                look = Look.decode(Look.encode(look))
                assert(look.costume == cut and look.gloves == 3 and look.shoeCut == 13)
                Dressing.set(look, "costume", 1)
                assert(Look.encode(look) == layered)
            end
            Dressing.set(look, "shorts", 1)
            assert(look.bottom == inner and look.bottomColor == 71 and look.shortsColor == 27)
        end
        for cut = 61, 64 do
            Dressing.set(look, "bottom", cut)
            assert(look.bottom == cut and look.shorts == 1)
            Dressing.set(look, "shorts", short)
            assert(look.bottom == 1 and look.shorts == short)
        end
    end
end

-- Preview all cuts without modifying the source. Save in a real shop and equip again at home.
local function verify(body)
    local sim = Simulation.new(Game)
    local start = Look.neutral()
    start.body = body
    local code = Look.encode(start)
    local p = assert(sim:join(1, "Local"))
    assert(Game.characters.request(sim, p, "start 29 " .. code .. " Mika West") == "saved")
    p = sim.players[1]
    local x, z = p.x, p.z
    local cash, bank = p.economy.cash, p.economy.bank
    for _, group in ipairs(groups) do
        local slot = group.slot
        local picker = assert(catalogue(start, group))
        assert(not catalogue(start, group, p.wardrobe))
        assert(#picker.ids == group.last - group.first + 1)
        for cut = group.first, group.last do
            picker:choose(cut - group.first + 1)
            local draft = picker.draft
            assert(draft[slot] == cut and Look.encode(start) == code and p.state.look == code)
            Dressing.set(draft, slot == "shoeCut" and "shoeColor" or slot .. "Color", 128)
            Dressing.set(draft, slot == "shoeCut" and "shoeAccent" or slot .. "Print", 128)
            local change = Look.encode(draft)
            assert(Look.decode(change)[slot] == cut and Look.encode(Look.decode(change)) == change)
            local before = p.wardrobe
            assert(not Game.characters.equip(p, change) and p.wardrobe == before)
            p.x, p.z = shop()
            assert(Game.characters.equip(p, change))
            assert(p.economy.cash == cash and p.economy.bank == bank)
            local saved = Game.characters.parse(Game.characters.packet(p, "saved"))
            assert(saved.code == change and Ownership.has(saved.owned, slot, cut))
            assert(#catalogue(start, group, saved.owned).ids == cut - group.first + 1)
            p.x, p.z = x, z
            assert(Game.characters.equip(p, code) and Game.characters.equip(p, change))
            assert(Game.characters.equip(p, code))
        end
    end
    local record = assert(Game.profile.encode(p))
    local restored = Game.spawn(2, "Local")
    assert(Game.profile.restore(sim.world, restored, {}, record, Game.radius))
    assert(restored.wardrobe == p.wardrobe and restored.state.look == code)
    assert(not Ownership.has(restored.wardrobe, "bottom", 4))
    assert(not Ownership.has(restored.wardrobe, "shorts", 2))
end

for body = 1, 2 do
    layers(body)
    verify(body)
end
print("PASS workwear | 30 cuts, both rigs, original pairs, preview, free shop, ownership and profile restore")
