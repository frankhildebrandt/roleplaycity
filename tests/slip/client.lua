-- Slipping on the screen. The sender reads one short line, and the client of the receiver shows nothing at all.
local Bags = require("games.linden.economy.bags")
local Combat = require("games.linden.combat")
local Desk = require("tests.trade.desk")
local Inbox = require("games.linden.social.inbox")
local Kit = require("tests.luggage")
local d = Desk.new()
local s, inbox = d.s, d.inbox
local sim, ben, ida = s.sim, s.ben, s.ida

-- A stack offers one, half and all. The number of the person and the place of the thing go out, never a name.
d:stock({haze = 5, apple = 1})
d:press(key.tab)
d:step()
local slot = d:field("haze").slot
d:click(d:field("haze"), 1)
d:choose("Zustecken")
assert(d:offers("Alle 5 Stück") and d:offers("Die Hälfte · 2 Stück") and d:offers("1 Stück"))
d:choose("Die Hälfte")
assert(d:last() == ("slip %d pocket %d 2 haze"):format(ida.id, slot) or d:last():find("^econ view"))
d:step()
d:step()
assert(d:reads("Zugesteckt: 2 × Hafennebel") and Kit.count(ida.economy.pocket, "haze") == 2 and d:field("haze").count == 3)

-- What grew in the meantime without a word stays: the number on the screen counts.
ben.nextSlip = nil
d:click(d:field("haze"), 1)
s:change(ben, function(e) e.pocket.slots[slot].count = 5 end)
d:choose("Zustecken")
d:choose("Alle 3 Stück")
d:step()
d:step()
assert(d:reads("Zugesteckt: 3 × Hafennebel") and Kit.count(ben.economy.pocket, "haze") == 2)

-- A single thing goes at once, and a second attempt has to wait.
d:click(d:field("apple"), 1)
d:choose("Zustecken")
d:step()
assert(d:reads("Warte einen Moment, bevor du es wieder versuchst.") and Kit.count(ben.economy.pocket, "apple") == 1)

-- Whole bags have no such entry, and neither has anybody too far away. Somebody in cuffs or asleep can be reached.
s:change(ben, function(e) Kit.pack(e, {water = 1}) end)
ida.state.cuffs = 2
d:ui():refresh()
d:step()
d:step()
local function menu(place)
    d:ui().menu = nil
    d:click(place, 1)
    return d:ui().menu
end
menu(d:layout().places.back)
assert(not d:offers("Zustecken") and d:offers("Handeln"))
menu(d:field("apple"))
assert(d:offers("Zustecken"))
s:put(ida, ben.x, ben.z - 1.8)
d:step()
menu(d:field("apple"))
assert(not d:offers("Zustecken") and d:offers("Handeln"))
s:put(ida, ben.x, ben.z - 40)
d:step()
menu(d:field("apple"))
assert(not d:offers("Zustecken") and not d:offers("Handeln") and not d:layout().deal)

-- The menu with the numbers closes once the only person it is about has gone, and what everybody sees has no entry at all.
s:put(ida, ben.x, ben.z - 1)
d:step()
menu(d:field("haze"))
d:choose("Zustecken")
assert(d:offers("1 Stück"))
s:put(ida, ben.x, ben.z - 1.8)
d:step()
d:step()
assert(not d:ui().menu)
s:change(ben, function(e) Kit.wear(e, "left", Bags.article("bread")) end)
s:put(ida, ben.x, ben.z - 1)
d:ui():refresh()
d:step()
d:step()
menu(d:layout().places.left)
assert(d:offers("Handeln") and not d:offers("Zustecken"))
ida.state.cuffs = nil

-- Neither has a drawn weapon, although it still lies in the pocket.
d:stock({pistol = 1, haze = 2})
d:ui():refresh()
d:step()
d:step()
menu(d:field("pistol"))
assert(d:offers("Zustecken"))
assert(Combat.toggle(ben, "pistol") == "drawn")
d:step()
menu(d:field("pistol"))
assert(d:offers("Handeln") and not d:offers("Zustecken"))
menu(d:field("haze"))
assert(d:offers("Zustecken"))
Combat.holster(ben)
d:step()

-- Somebody else comes in with the number of "ida" while the menu is open. Nothing goes to them, and nobody asks them.
ben.nextSlip, ben.nextTrade = nil, nil
local function swap(path, prefix, told)
    menu(d:field("haze"))
    for _, entry in ipairs(path) do d:choose(entry) end
    local count = #d.sent
    sim:leave(ida.id)
    local other = s.f:join(4, "Ria")
    s:put(other, ben.x, ben.z - 1)
    d:choose(prefix)
    d:step()
    assert(#d.sent == count and not d:ui().menu and d:reads("Die Person ist nicht mehr da.") == told and not ben.trade)
    assert(Kit.count(other.economy.pocket, "haze") == 0 and Kit.count(ben.economy.pocket, "haze") == 2)
    sim:leave(other.id)
    s.ida, inbox.aidNote = s.f:join(4, "Ida"), nil
    ida = s.ida
    s:put(ida, ben.x, ben.z - 1)
    d:step()
end
swap({}, "Handeln", true)
swap({}, "Zustecken", false)
swap({"Zustecken"}, "1 Stück", false)
s:put(s.doctor, ben.x + 1.2, ben.z)
d:step()
swap({"Zustecken", "1 Stück"}, "Vor dir", true)
s:put(s.doctor, ben.x + 40, ben.z)

-- A bag on the ground or in the locker is not in the hands of anybody.
s:put(ida, ben.x, ben.z - 1)
d:press(key.tab)

-- Now "ben" is the one who gets something, with the inventory open and closed. The screen stays the same to the last text.
d:stock({bread = 1}, {spark = 3})
s:change(ben, function(e) e.quick = {"spark"} end)
d:press(key.tab)
d:step()
d:step()
inbox.aidNote = nil
d:step()
local before, sound, receipt = d:screen(), d.client.hud.tone, inbox.economy
ida.nextSlip = nil
s.f.sent = {}
d:ida(("slip %d %s 2 spark"):format(ben.id, Kit.at(ida.economy.pocket, "spark")))
assert(Kit.count(ben.economy.pocket, "spark") == 2)
d:step()
for _, entry in ipairs(s.f.sent) do assert(entry[1] ~= ben.id, entry[2]) end
assert(d:screen() == before and d.client.hud.tone == sound and inbox.economy == receipt)
assert(not inbox.alert and not inbox.aidNote and not inbox.warning and not inbox.shortcut and not d:field("spark"))

-- The next look shows the thing like everything else, without a remark, a mark or the sound of a booking.
d:press(key.tab)
d:press(key.tab)
d:step()
d:step()
local cell = d:field("spark")
assert(cell.count == 2 and not cell.laid and inbox.economy.status == "ready" and not d:ui().note and not d:ui():alert())
assert(not inbox.alert and d.client.hud.tone == sound and #inbox.notices == 0)

-- Every answer of the server has a sentence, and none of them says more about the bags of the other person.
local phone = Inbox.new()
for _, reason in ipairs({"wait", "offline", "far", "busy", "changed", "bag", "seen", "full", "error", "invalid"}) do
    phone.aidNote = nil
    phone:receive("slip refused " .. reason)
    assert(phone.aidNote, reason)
end
phone.aidNote = nil
phone:receive("slip nonsense 1")
assert(not phone.aidNote)
d:close()
