local Dressing = require("games.linden.editor.dressing")
local Editor = require("games.linden.editor")
local Fabrics = require("games.linden.character.fabrics")
local Game = require("games.linden")
local Look = require("games.linden.character.look")
local Ownership = require("games.linden.character.ownership")
local Pieces = require("games.linden.character.separates")
local Protocol = require("engine.protocol")
local Simulation = require("engine.simulation")
local State = require("games.linden.state")
local Style = require("games.linden.editor.style")
local Venues = require("games.linden.island.venues")
local Picker = require("games.linden.editor.wardrobe_picker")
local equip, set = Game.characters.equip, Dressing.set

local function copy(look)
    return Look.decode(Look.encode(look))
end

-- Swapping a cut never resets the dye, fabric, print, or choices above and below that layer.
local function combinations(body)
    local look = Look.neutral()
    look.body = body
    set(look, "top", 2)
    set(look, "topColor", 8)
    set(look, "topPrint", 63)
    set(look, "jacket", 3)
    set(look, "jacketPrint", 59)
    local corset = Look.encode(look)
    set(look, "shirt", 3)
    set(look, "shirtMotif", 25)
    assert(look.outfit == 4 and look.jacket == 3 and look.top == 1)
    set(look, "top", 20)
    set(look, "jacket", 2)
    assert(look.top == 20 and look.outfit == 8 and look.jacket == 2 and look.shirtMotif == 25)
    set(look, "coat", 6)
    assert(look.jacket == 1 and look.top == 20)
    set(look, "jacket", 3)
    set(look, "top", 2)
    set(look, "shirtMotif", 1)
    assert(Look.encode(look) == corset)
    set(look, "trousers", 8)
    set(look, "swimTop", 2)
    set(look, "swimBottom", 14)
    set(look, "swimTopPrint", 23)
    set(look, "swimBottomPrint", 64)
    set(look, "top", 7)
    set(look, "stockingLength", 5)
    set(look, "shoePair", 7)
    local full = Look.encode(look)
    set(look, "jacket", 1)
    assert(look.swimTop == 2 and look.swimBottom == 14 and look.top == 7)
    set(look, "top", 1)
    assert(look.swimTop == 2 and look.swimBottom == 14 and look.trousers == 8)
    set(look, "top", 7)
    set(look, "jacket", 3)
    assert(Look.encode(look) == full)
    for _, cut in ipairs({"dress", "suit", "costume"}) do
        set(look, cut, 2)
        set(look, cut, 1)
        assert(Look.encode(look) == full)
    end
    set(look, "bottom", 2)
    assert(look.swimBottom == 14 and look.swimTop == 2 and look.jacket == 3)
    set(look, "briefs", 4)
    assert(look.bottom == 2 and look.swimBottom == 1)
    set(look, "foundation", 6)
    assert(look.swimTop == 1 and look.bra == 6 and look.top == 7 and look.jacket == 3)
    set(look, "trousers", 5)
    assert(look.bottom == 1 and look.briefs == 4 and look.shoeCut > 1 and look.stockings > 1)
    for _, bottom in ipairs({5, 6, 7}) do
        set(look, "bottom", bottom)
        set(look, "shorts", 2)
        set(look, "shortsColor", 7)
        set(look, "shortsPrint", 47)
        assert(look.trousers == 8 and look.bottom == bottom and look.shorts == 2)
        set(look, "shorts", 1)
        assert(look.bottom == bottom and look.briefs == 4)
        set(look, "shorts", 3)
        set(look, "trousers", 3)
        assert(look.bottom == 1 and look.shorts == 1 and look.shortsPrint == 47)
    end
end

-- Captured with the 109-field encoder, including the last beard and cuff fields and original item bits.
local function released()
    local code = "p0t2070VVVVVVOOOOOJ00000000007330222220000000000000000000000004EA0000F1"
    local blank = "0000000000000001"
    local owned = "810101018111010109090101010101010101010101010101010101" .. blank:rep(24)
        .. "000000000000001100000000000040010000000000000401" .. blank:rep(4) .. "0000000000008"
    assert(Look.valid(code) and Ownership.valid(owned))
    local old = Look.decode(code)
    assert(old.swim == 5 and old.swimColor == 15 and old.swimPrint == 11)
    assert(old.stockingsCuff == 16 and old.beardCut == 2 and Look.encode(old) == code)
    assert(Ownership.initial(code) == owned)
    local draft = copy(old)
    set(draft, "swimTop", 1)
    assert(draft.swimBottom == 2 and draft.swimBottomColor == 15 and draft.swimBottomPrint == 11)
    assert(Ownership.accept(owned, old, draft, false, false))
    set(draft, "swimTop", 3)
    assert(not Ownership.accept(owned, old, draft, false, false))
end

-- Every old two-piece still decodes byte-for-byte, and each former purchase grants both halves.
local function legacy()
    for cut = 2, 4 do
        local old = Look.neutral()
        old.swim, old.swimColor, old.swimPrint = cut, 3, 10
        local code, owned = Look.encode(old), Ownership.add(nil, old)
        local draft = Look.decode(code)
        assert(Dressing.value(draft, "suit") == cut and Look.encode(draft) == code)
        set(draft, "vest", 2)
        assert(Pieces.suit(draft.swim) == cut and draft.trousers == 8 and draft.swimTop == 1)
        assert(Ownership.accept(owned, old, draft, false, false))
        set(draft, "vest", 1)
        assert(draft.bra == 17 and Dressing.value(draft, "vest") == 1)
        assert(draft.swimColor == old.swimColor and draft.swimPrint == old.swimPrint)
    end
    for i, cut in ipairs(Pieces.pairs) do
        if i > 1 then
            local old = Look.neutral()
            old.swim, old.swimColor, old.swimPrint = cut, 15, 11
            local code = Look.encode(old)
            local owned = Ownership.initial(code)
            local draft = Look.decode(code)
            assert(Dressing.value(draft, "swimTop") == i and Dressing.value(draft, "swimBottom") == i)
            assert(Dressing.value(draft, "suit") == 1 and Look.encode(draft) == code)
            set(draft, "swimTop", 1)
            assert(draft.swimBottom == i and draft.swim == 1 and draft.swimBottomPrint == 11)
            assert(Ownership.accept(owned, old, draft, false, false))
            set(draft, "swimTop", i)
            set(draft, "swimBottom", 1)
            assert(draft.swimTop == i and draft.swimTopColor == 15)
            assert(Ownership.accept(owned, old, draft, false, false))
        end
    end
    for _, outfit in ipairs({2, 3, 7, 8}) do
        local old = Look.neutral()
        old.outfit, old.trousers = outfit, outfit
        local draft = copy(old)
        Pieces.unpack(draft)
        assert(draft.outfit == 8 and draft.trousers == outfit)
        assert(Ownership.accept(Ownership.initial(Look.encode(old)), old, draft, false, false))
        if outfit == 7 then assert(draft.top == 26 and draft.coat == 22) end
        if outfit < 4 then assert(draft.jacket == outfit and draft.vest == 2) end
    end
    for _, pair in ipairs({{4, 7, 2}, {17, 5, 3}}) do
        local old = Look.neutral()
        old.trousers, old.bottom, old.bottomColor, old.bottomPrint = 8, pair[1], 12, 14
        local code = Look.encode(old)
        local owned, draft = Ownership.initial(code), copy(old)
        assert(Dressing.value(draft, "shorts") == pair[3] and Look.encode(draft) == code)
        set(draft, "shorts", 1)
        assert(draft.shorts == 1 and draft.bottom == pair[2])
        assert(draft.shortsColor == 12 and draft.shortsPrint == 14)
        assert(Ownership.accept(owned, old, draft, false, false))
        set(draft, "shorts", pair[3])
        set(draft, "trouserCut", 1)
        assert(draft.bottom == 1 and draft.shorts == pair[3])
        assert(Ownership.accept(owned, old, draft, false, false))
    end
    local single = Look.neutral()
    single.swim, single.swimColor, single.swimPrint = 3, 8, 11
    single.bottom, single.bottomColor, single.bottomPrint = 5, 8, 11
    local owned = Ownership.add(nil, single)
    for _, slot in ipairs({"shorts", "swimTop", "swimBottom"}) do
        assert(not Ownership.has(owned, slot .. "Color", 8) and not Ownership.has(owned, slot .. "Print", 11))
    end
end

-- Use a real local simulation and the authoritative shop rectangles, without a network or a client.
local function shopping()
    local sim = Simulation.new(Game)
    local p = assert(sim:join(1, "Local"))
    local look, stores = Look.neutral(), 0
    local start = "start 29 " .. Look.encode(look) .. " Mika West"
    assert(Game.characters.request(sim, p, start) == "saved")
    p = sim.players[1]
    local x, z = p.x, p.z
    local function try(field, value)
        local change = copy(look)
        set(change, field, value)
        return equip(p, Look.encode(change))
    end
    for _, site in ipairs(Venues) do
        if site.service == "shop" then
            stores = stores + 1
            local origin = site.origin
            local angle = math.rad(origin.yaw)
            p.x, p.z = origin.x - 3 * math.sin(angle), origin.z - 3 * math.cos(angle)
            set(look, "swimTop", stores + 1)
            set(look, "swimTopPrint", 64 - stores)
            set(look, "top", 7)
            set(look, "topMotif", 25)
            set(look, "jacket", 3)
            set(look, "shorts", 2)
            set(look, "shortsPrint", 64)
            set(look, "vest", 3)
            set(look, "vestPrint", 56)
            set(look, "stockingLength", 22)
            set(look, "stockingsPrint", 61)
            set(look, "socks", 2)
            set(look, "socksPrint", 27)
            assert(equip(p, Look.encode(look)), site.name)
            assert(not try("body", 2))
            p.x, p.z = x, z
            assert(Ownership.has(p.wardrobe, "swimTop", stores + 1))
            assert(not Ownership.has(p.wardrobe, "swimBottom", stores + 1))
            local before, owned = p.state.look, p.wardrobe
            assert(not try("swimBottom", stores + 1) and not try("swimTopPrint", 64))
            assert(not try("topMotif", 24) and not try("coat", 4) and not try("shirtMotif", 25))
            assert(not try("shorts", 3) and not try("shortsPrint", 63))
            assert(not try("vest", 4) and not try("vestPrint", 57))
            assert(not try("stockingLength", 23) and not try("stockingsPrint", 62))
            assert(not try("socksPrint", 28) and not try("suit", 2))
            assert(not equip(p, before .. "!") and not equip(p, before .. string.rep("a", 160)))
            assert(p.state.look == before and p.wardrobe == owned)
            assert(try("jacket", 1) and equip(p, before))
            p.state.duty = 1
            assert(not try("jacket", 1))
            p.state.duty = nil
        end
    end
    assert(stores > 0)
    local editor = Editor.new({name = "Mika", hidden = true}, {})
    editor.profile, editor.remember = Game.characters.parse(Game.characters.packet(p, "saved")), {}
    editor:open(p, true)
    editor.sheet:locate("swimTop")
    editor:browse(editor.row)
    -- The owned cuts may spread over several categories.
    local function pick(id)
        for i, group in ipairs(editor.picker.groups) do
            for j, choice in ipairs(group.ids) do
                if choice == id then
                    editor.picker:filter(i)
                    return editor.picker:choose(j)
                end
            end
        end
        error("Missing swim top " .. id)
    end
    local offered = 0
    for _, group in ipairs(editor.picker.groups) do offered = offered + #group.ids end
    assert(offered == stores + 1 and editor.picker:chosen() == stores + 1)
    pick(1)
    editor:cancel()
    assert(editor.sheet and editor.draft.swimTop == stores + 1)
    editor:browse(editor.row)
    pick(2)
    editor:save()
    assert(editor.draft.swimTop == 2 and not editor.pending)
    editor:save()
    assert(editor.pending and equip(p, editor.request:sub(4)))
    local record = assert(Game.profile.encode(p))
    local restored = Game.spawn(2, "Local")
    assert(record:match("^linden5 ") and Game.profile.restore(sim.world, restored, {}, record, Game.radius))
    assert(restored.state.look == p.state.look and restored.wardrobe == p.wardrobe)
    assert(Ownership.has(restored.wardrobe, "swimTop", stores + 1))
    local back = Look.decode(restored.state.look)
    assert(back.vest == 3 and back.vestPrint == 56 and back.stockings == 22 and back.stockingsPrint == 61)
    assert(back.socks == 2 and back.socksPrint == 27 and back.swimTop == 2)
    return stores
end

local function previews()
    local look = Look.neutral()
    set(look, "swimTop", 4)
    set(look, "top", 6)
    set(look, "jacket", 3)
    local before = Look.encode(look)
    local picker = Picker.new(look, Style[8][1], Style[8].view)
    assert(picker.groups[picker.group].name == "Crops")
    for i, group in ipairs(picker.groups) do
        if group.name == "Korsagen" then picker:filter(i) end
    end
    picker:choose(1)
    assert(picker.draft.top == 2 and picker.draft.swimTop == 4 and picker.draft.jacket == 3)
    picker:reset()
    assert(picker.draft.top == 1 and picker.draft.swimTop == 4 and Look.encode(look) == before)
    picker.history:step(picker, true)
    assert(picker.draft.top == 2)
    picker.history:step(picker, true)
    assert(Look.encode(picker.draft) == before)
    local cloth = Picker.new(look, Style[8][3], Style[8].view)
    assert(#cloth.groups == #Fabrics.families)
    cloth:filter(4)
    assert(cloth.groups[4].name == "Spitze" and #cloth.ids == 12)
    cloth:choose(10)
    assert(cloth.draft.topPrint == 23 and look.topPrint == 1)
    local owned = Picker.new(cloth.draft, Style[8][3], Style[8].view, Ownership.add(nil, cloth.draft))
    assert(#owned.groups == 2 and #owned.ids == 1 and owned.ids[1] == 23)
end

for body = 1, 2 do combinations(body) end
released()
legacy()
previews()
local shops = shopping()
require("tests.shift_shop")()
local total = require("tests.wardrobe_catalogue")()
local look = Look.neutral()
for _, field in ipairs(Look.fields) do look[field] = Look.limits[field] end
local code = Look.encode(look)
local state = State.encode({look = code, mode = 1, wave = 0, walk = 6})
-- Walking adds the full posture suffix to the three base symbols.
assert(#state == #code + 13 and #state <= Protocol.stateLimit)
local decoded = State.decode(state)
assert(decoded.look == code and decoded.walk == 6)
assert(#("start 99 " .. code .. " " .. ("Ö"):rep(32)) <= Protocol.requestLimit)
print(("PASS separates | %d choices, %d shops, %d-byte look, %d-byte state, purchases, fitting and inventory"):format(
    total, shops, #code, #state))
