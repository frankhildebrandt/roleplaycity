local Atlas = require("games.linden.island.atlas")
local Characters = require("games.linden.character.service")
local Details = require("games.linden.character.details")
local Economy = require("games.linden.economy.record")
local Look = require("games.linden.character.look")
local Holdings = require("tests.holdings")
local Picker = require("games.linden.editor.wardrobe_picker")
local Preview = require("games.linden.editor.preview")
local Style = require("games.linden.editor.style")

local cuts = {
    foundation = {"bra", 24, 26}, briefs = {"briefs", 19, 21},
    stockingLength = {"stockings", 24, 26}, socks = {"socks", 5, 8},
}

local function visit(player, id)
    local origin = Atlas.targets[id].origin
    local yaw = math.rad(origin.yaw)
    player.x, player.z = origin.x - math.sin(yaw) * 3, origin.z - math.cos(yaw) * 3
end

local function family(picker)
    picker:arrange("brands")
    for i, group in ipairs(picker.groups) do
        if group.name == "Rollenmode" then return i, group.ids end
    end
end

-- Exercise both detail layouts with every high-bit pair and the longest hair escape.
-- The newest shoe needs the spacious page, which may use the full profile length.
local function packed()
    for pair = 5, 8 do
        for _, set in ipairs({{1, 31, 127}, {145, 256, 127}, {Look.limits.coat, 256, 136},
                {145, Look.limits.shoeCut, Details.longest}, {Look.limits.coat, Look.limits.shoeCut, Details.longest}}) do
            local coat, shoeCut, longest = unpack(set)
            local look = Look.neutral()
            look.socks, look.neck, look.hat = pair, 4, 3
            look.socksColor, look.socksPrint = Look.limits.socksColor, 128
            look.hair, look.coat = Look.limits.hair, coat
            look.shoeCut = shoeCut
            look.stockings, look.stockingsCuff, look.stockingsWeave = 26, 16, 5
            local code = Look.encode(look)
            local copy = Look.decode(code)
            assert(#code <= longest and Look.encode(copy) == code)
            for _, key in ipairs(Look.fields) do assert(copy[key] == look[key], key) end
            look.socks = pair - 4
            local previous = Look.encode(look)
            assert(previous ~= code and Look.decode(previous).socks == pair - 4)
        end
    end
end

-- Each fitting starts with an old outfit, classic footwear and the original ownership bits.
local function tryOn(body, section, index, slot, id)
    local look = Look.neutral()
    look.body, look.age, look.outfit, look.trousers = body, 2, 4, 7
    local old = Look.encode(look)
    local p = {state = {look = old}, created = true, characterAge = 34, characterName = "Mika",
               x = 0, z = 0, economy = Economy.new()}
    Characters.join(p)
    local before, balances = p.closet, assert(Economy.encode(p.economy))
    local entry = section[1]
    local picker = Picker.new(look, entry, section.view)
    picker:filter(assert(family(picker)))
    picker:choose(index)
    assert(picker.draft[slot] == id and picker:chosen() == picker.ids[index])
    assert(Look.encode(look) == old and p.closet == before)
    local code = Look.encode(picker.draft)
    local preview = setmetatable({view = section.view, zoom = 1}, Preview)
    local shown = Look.decode(preview:selection(picker.draft, false))
    assert(shown[slot] == id and preview.notice)
    if slot == "bra" then assert(shown.outfit == 8) end
    if slot == "briefs" then assert(shown.trousers == 8) end
    if slot == "stockings" then assert(shown.socks == 4 and shown.shoes == 4) end
    if slot == "socks" then assert(shown.shoes == 4 and shown.shoeCut == 1) end
    preview.zoom = 0
    assert(preview:selection(picker.draft, false) == code and Look.encode(picker.draft) == code)
    assert(not Characters.equip(p, code))
    visit(p, "friseur")
    assert(not Characters.equip(p, code) and p.closet == before and p.state.look == old)
    assert(Holdings.wear(p, code) and Holdings.has(p.closet, slot, id))
    local profile = assert(Characters.parse(Characters.packet(p, "saved")))
    assert(profile.code == code and Holdings.valid(p.closet))
    for key, range in pairs(cuts) do
        for value = range[2], range[3] do
            assert(Holdings.has(p.closet, range[1], value) == (key == entry[1] and value == id))
        end
    end
    p.x, p.z = 0, 0
    assert(Characters.equip(p, old) and Characters.equip(p, code))
    assert(Economy.encode(p.economy) == balances)
end

packed()
local count = 0
for _, section in ipairs(Style) do
    local field = section[1][1]
    if cuts[field] then
        local slot, first, last = unpack(cuts[field])
        for id = first, last do
            for body = 1, 2 do
                tryOn(body, section, id - first + 1, slot, id)
                count = count + 1
            end
        end
    end
end
assert(count == 26)
print("PASS shifts | 26 fittings, shop permissions, unchanged balances and individual ownership")
