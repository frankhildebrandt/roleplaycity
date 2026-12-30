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
local Holdings = require("tests.holdings")
local Footwear = require("games.linden.character.footwear")
local Appearance = require("games.linden.duty.appearance")
local Dressing = require("games.linden.editor.dressing")
local Preview = require("games.linden.editor.preview")

-- Dress a figure without any of the new pairs.
local function previous(body)
    local look = Look.neutral()
    look.body, look.hair, look.bustL = body, Look.limits.hair, 2
    look.stockings, look.stockingsWeave, look.swimPrint = 6, 6, 16
    local owned = Holdings.initial(Look.encode(look))
    assert(Holdings.valid(owned))
    assert(not Holdings.has(owned, "shoeCut", 2) and Holdings.has(owned, "shoeCut", 1))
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
        local acquired = Holdings.add(owned, look)
        assert(Holdings.valid(acquired) and Holdings.has(acquired, "shoeCut", cut))
        assert(not Holdings.has(owned, "shoeCut", cut))
        assert(Appearance.dress(look, 8).shoeCut == 1 and look.shoeCut == cut)
    end
end

-- Close-ups must not alter the actual outfit.
local function closeups(body)
    local look = previous(body)
    local preview = setmetatable({player = {}}, Preview)
    Dressing.set(look, "shoeCut", 17)
    look.costume, look.stockings, look.socks = 17, 15, 4
    local saved = Look.encode(look)
    preview:frame("socks", look)
    assert(preview.zoom == 1)
    local exposed = Look.decode(preview:selection(look, false))
    assert(exposed.shoeCut == 1 and exposed.stockings == 15 and preview.notice)
    preview:frame("feet", look)
    assert( Look.decode(preview:selection(look, false)).shoeCut == 17)
    preview.zoom, preview.player.yaw = 0.34, 1.52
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
    local owned = Holdings.initial(code)
    assert(Holdings.has(owned, "shoeCut", cut) and not Holdings.has(owned, "shoeCut", 32))
end
assert(#Footwear.names == 258 and #Dressing.pairs == 261)
assert(Look.limits.shoeCut == #Footwear.names)
for _, body in ipairs(bodies) do
    palette(body)
    closeups(body)
end
local combinations = #bodies * (#Footwear.names-1) * Look.limits.shoeColor * Look.limits.shoeAccent
print("PASS footwear | " .. combinations .. " model and colour combinations, inventory, duty and old profiles")
