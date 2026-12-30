local mode = arg and arg[3]
if mode == "steps" then return require("tests.footwear_steps") end
local bodies = {1, 2}
if mode == "wardrobe" then
    assert(arg[4] == "1" or arg[4] == "2", "Expected body 1 or 2")
    bodies = {tonumber(arg[4])}
elseif mode == "heels" then
    assert(Rig, "Heel posture requires the native rig")
    return require("tests.heel_posture")
elseif Rig then
    require("tests.heel_posture")
end

local Look = require("games.linden.character.look")
local Ownership = require("games.linden.character.ownership")
local Footwear = require("games.linden.character.footwear")
local Appearance = require("games.linden.duty.appearance")
local Dressing = require("games.linden.editor.dressing")
local Preview = require("games.linden.editor.preview")
local Sheet = require("games.linden.editor.sheet")

-- Dress a figure without any of the new pairs.
local function previous(body)
    local look = Look.neutral()
    look.body, look.hair, look.bustL = body, Look.limits.hair, 2
    look.stockings, look.stockingsWeave, look.swimPrint = 6, 6, 16
    local owned = Ownership.initial(Look.encode(look))
    assert(Ownership.valid(owned))
    assert(not Ownership.has(owned, "shoeCut", 2) and Ownership.has(owned, "shoeCut", 1))
    return look, owned
end

-- Check every model in all pairs of colours.
local function palette(body)
    local look, owned = previous(body)
    for cut = 2, #Footwear.names do
        Dressing.set(look, "shoeCut", cut)
        assert(look.shoes == 4 and look.stockings == 6)
        assert(Dressing.value(look, "shoePair") == cut + 3 and Dressing.pairs[cut + 3] == Footwear.names[cut])
        for color = 1, Look.limits.shoeColor do
            for accent = 1, Look.limits.shoeAccent do
                look.shoeColor, look.shoeAccent = color, accent
                local copy = Look.decode(Look.encode(look))
                assert(copy.bustL == 2 and copy.stockingsWeave == 6)
                assert(copy.shoeCut == cut and copy.shoeColor == color and copy.shoeAccent == accent)
            end
        end
        local acquired = Ownership.add(owned, look)
        assert(Ownership.valid(acquired) and Ownership.has(acquired, "shoeCut", cut))
        assert(not Ownership.has(owned, "shoeCut", cut))
        assert(Appearance.dress(look, 8).shoeCut == 1 and look.shoeCut == cut)
    end
end

-- Inventory cycling only visits owned pairs. Close-ups must not alter the actual outfit.
local function closet(body)
    local look, owned = previous(body)
    local preview = setmetatable({player = {}}, Preview)
    local editor = {draft = look, remember = {}, preview = preview, profile = {owned = owned}}
    local sheet = Sheet.new(editor)
    sheet:locate("shoePair")
    assert(preview.view == "feet")
    sheet:change(1)
    assert(look.shoeCut == 1 and look.shoes == 4)
    sheet:change(1)
    assert(look.shoeCut == 1 and look.shoes == 1)
    for _, cut in ipairs({7, 17, 47, 192, 193, 256, 29}) do
        Dressing.set(look, "shoeCut", cut)
        editor.profile.owned = Ownership.add(editor.profile.owned, look)
    end
    sheet:change(-1)
    assert(look.shoeCut == 17)
    sheet:change()
    assert(look.shoeCut == 1 and look.shoes == 4)
    sheet:change()
    assert(look.shoeCut == 17)
    for _, cut in ipairs({29, 47, 192, 193, 256, 1, 1, 7}) do
        sheet:change(1)
        assert(look.shoeCut == cut)
    end
    sheet:change(1)
    assert(look.shoeCut == 17)
    look.costume, look.stockings, look.socks = 17, 15, 4
    local saved = Look.encode(look)
    sheet:locate("socks")
    assert(preview.view == "socks" and preview.zoom == 1)
    local exposed = Look.decode(preview:selection(look, false))
    assert(exposed.shoeCut == 1 and exposed.stockings == 15 and preview.notice)
    sheet:locate("shoeColor")
    assert(preview.view == "feet" and Look.decode(preview:selection(look, false)).shoeCut == 17)
    preview.zoom, preview.player.yaw = 0.34, 1.52
    sheet:locate("shoeAccent")
    assert(preview.zoom == 0.34 and preview.player.yaw == 1.52)
    assert(preview:selection(look, false) == saved and not preview.notice)
    for _, view in ipairs({"feet", "socks", "hosiery"}) do
        preview.view, preview.zoom = view, 1
        local close = Look.decode(preview:selection(look, false))
        assert(close.costume == 1 and close.trousers == 8 and close.briefs == 6)
        assert(close.shoeCut == (view == "feet" and 17 or 1) and close.shoes == 4)
        assert(close.stockings == 15)
        preview.zoom = 0
        assert(preview:selection(look, false) == saved and Look.encode(look) == saved)
    end
    Dressing.set(look, "shoes", 2)
    assert(look.shoeCut == 1 and look.shoes == 2)
end

-- These were encoded before the second shoe library existed.
for cut, code in pairs({
    [1] = "C002070VVVVVVOOOOOJ01m0000000330222220000000005000000000000000000026",
    [31] = "C002070VVVVVVOOOOOJ03m0000000330222220000000005000000000000000000U26",
}) do
    local old = Look.decode(code)
    assert(old.shoeCut == cut and old.shoes == (cut == 1 and 2 or 4) and Look.encode(old) == code)
    local owned = Ownership.initial(code)
    assert(Ownership.has(owned, "shoeCut", cut) and not Ownership.has(owned, "shoeCut", 32))
end
assert(#Footwear.names == 256 and #Dressing.pairs == 259)
assert(Look.limits.shoeCut == #Footwear.names)
for _, body in ipairs(bodies) do
    palette(body)
    closet(body)
end
local combinations = #bodies * (#Footwear.names-1) * Look.limits.shoeColor * Look.limits.shoeAccent
print("PASS footwear | " .. combinations .. " model and colour combinations, inventory, duty and old profiles")
