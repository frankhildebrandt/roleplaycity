-- The screen of somebody who trades: the request, the table with both sides, and what every answer of the server says.
local Desk = require("tests.trade.desk")
local Kit = require("tests.luggage")
local Inbox = require("games.linden.social.inbox")
local d = Desk.new()
local s, inbox = d.s, d.inbox
local ben, ida = s.ben, s.ida

-- Somebody unknown asks. Neither the bar nor anything else knows the name.
d:stock({haze = 5, apple = 2, pistol = 1}, {spark = 4})
d:ida("trade ask " .. ben.id)
d:step(nil, 0.1)
assert(d:reads("Vor dir möchte jemand mit dir handeln") and d:reads("J   Annehmen") and not d:reads("Ida"), d:screen())
assert(inbox.trade.asked and d.client.hud.tone.name == "ping")
-- A key that was meant for something else when the bar appeared does not answer yet.
d:step({key = ("N"):byte()}, 0.1)
assert(inbox.trade and ben.trade)
d:press("N")
assert(not ben.trade and not inbox.trade and d:last() == "trade decline" and inbox.aidNote.text == "Handel abgelehnt.")

-- Accepted over the open inventory, where a click works as well. The table opens by itself and closes back to it.
ida.nextTrade = nil
d:press(key.tab)
d:step()
local inventory = d:ui()
d:ida("trade ask " .. ben.id)
d:step()
d:step()
assert(d:reads("J   Annehmen") and d:reads("Inventar"))
d:press("J")
assert(d:last() == "trade accept")
d:step()
assert(d:table() and ben.trade.sides and d:table().before == inventory)
d:step()
assert(d:reads("Person vor dir") and d:reads("Du") and not d:reads("Ida") and d:reads("Noch nicht bestätigt"))

-- An empty table cannot be confirmed. A click lays everything down, a second one right after it changes nothing.
d:click(d:layout().confirm)
assert(not d:last():find("confirm"))
local cell = d:field("haze")
d:click(cell)
assert(d:last() == ("trade put pocket %d 0"):format(cell.slot))
local count = #d.sent
d:step({x = cell.cx, y = cell.cy}, 0.1)
assert(#d.sent == count)
d:step()
assert(#inbox.trade.mine.rows == 1 and d:field("haze").laid == 5 and d:reads("5 × Hafennebel") and d:reads("Tisch"))

-- The menu splits a stack, a drag works too, and the changed table has to rest before it can be confirmed.
d:click(d:field("haze"), 1)
assert(d:offers("Alle 5 Stück") and d:offers("Vom Tisch nehmen"))
d:choose("Die Hälfte · 2")
assert(d:last() == ("trade put pocket %d 2"):format(cell.slot))
d:click(d:field("haze"), 1)
d:choose("Alle 5 Stück")
assert(d:last() == ("trade put pocket %d 5"):format(cell.slot))
d:click(d:field("haze"), 1)
d:choose("Die Hälfte · 2")
d:drag(d:field("apple"), d:layout().mine)
assert(d:last() == ("trade put pocket %d 0"):format(d:field("pistol").slot - 0) or d:last():find("^trade put pocket %d+ 0$"))
s:trade(ida, "put " .. Kit.at(ida.economy.pocket, "spark") .. " 3")
d:step(nil, 0.1)
assert(d:reads("2 / 5") and d:reads("3 × Leuchtstaub") and d:reads("Angebot geändert") and d:layout().confirm.off)
d:step(nil, 1.1)
assert(not d:layout().confirm.off)

-- Cash starts with any digit. Esc forgets it, a click next to it takes it over, and too much never leaves the screen.
count = #d.sent
d:type("12,5")
assert(d:ui().amount == "12,5" and d:reads("12,5|") or d:reads("12,5 "))
d:press(key.escape)
assert(not d:ui().amount and d:table() and #d.sent == count)
d:type("99999")
d:press(key.enter)
assert(d:reads("So viel Bargeld") and #d.sent == count)
d:click(d:layout().cash)
d:type("12,50")
d:click(d:layout().confirm)
assert(d:last() == "trade cash 1250" and inbox.trade.mine.cash == 1250)
d:step(nil, 0.1)
assert(d:reads("12,50 EUR"))

-- Confirm names the number of the table. A swap of the other side lifts it, tells so and marks what is new.
d:step(nil, 1.1)
d:click(d:layout().confirm)
assert(d:last() == "trade confirm " .. ben.trade.stamp and inbox.trade.mine.ready)
d:step()
assert(d:reads("Zurücknehmen") and d:reads("Bestätigt") and d:reads("Warte auf die andere Seite"))
s:trade(ida, "drop " .. Kit.at(ida.economy.pocket, "spark"))
d:step(nil, 0.1)
assert(not inbox.trade.mine.ready and d:reads("Entfernt: 3 × Leuchtstaub") and d:reads("Die andere Seite hat etwas geändert"))
s:trade(ida, "put " .. Kit.at(ida.economy.pocket, "spark") .. " 1")
d:step(nil, 0.1)
assert(inbox.trade.theirs.rows[1].fresh and d:layout().confirm.off)
d:step(nil, 4)
assert(d:reads("Noch nicht bestätigt") and not d:reads("Angebot geändert"))
d:click(d:layout().confirm)
d:step()
d:click(d:layout().confirm)
assert(d:last() == "trade revoke" and not inbox.trade.mine.ready)

-- A click on an own row takes it back.
d:step()
d:click(d:layout().mine.rows[1])
assert(d:last():find("^trade drop pocket %d+$") and #inbox.trade.mine.rows == 1)

-- The keys reach everything, in the smallest window as well.
d.width, d.height = 560, 420
d:step()
for i = 1, #d:layout().cells do
    d:ui().page.row = i
    d:step()
end
d:ui().page.row = d:layout().confirm.index
d:step(nil, 1)
d:press(key.enter)
assert(d:last():find("^trade confirm ") and inbox.trade.mine.ready)
s:trade(ida, "confirm " .. ben.trade.stamp)
assert(not ben.trade and not inbox.trade)
d:step()
assert(d:ui() == inventory and not d:table())
d:step()
assert(d:field("spark") and d:reads("Handel abgeschlossen."), "The inventory comes back with the new things")
d.width, d.height = 1280, 800

-- The menu of a thing remembers it for the table. A contact has a name, and the request can be taken back.
d:stock({haze = 5, apple = 2}, {})
inbox:receive(("contact %s %d 0 Ida Nord"):format(ida.number, ida.id))
d:ui():refresh()
d:step()
d:click(d:field("haze"), 1)
assert(d:offers("Handeln") and d:offers("Zustecken"))
d:choose("Handeln")
d:step()
assert(d:last() == "trade ask " .. ida.id and d:reads("Handel angefragt · Ida Nord") and d:reads("N   Zurückziehen"))
d:press("N")
assert(not ben.trade and inbox.aidNote.text:find("zurückgezogen") and not inbox.bait)
ben.nextTrade = nil
d:click(d:field("haze"), 1)
d:choose("Handeln")
s:trade(ida, "accept")
d:step()
d:step()
assert(d:table() and ben.trade.sides[ben].rows[1].good == "haze" and d:last():find("^trade put pocket %d+ 0$"))
d:step()
assert(d:reads("Ida Nord"))
-- A full bag needs its content to stay with it.
d:press(key.escape)
assert(d:last() == "trade close" and not ben.trade)
d:step()
assert(d:ui() == inventory)
d:press(key.tab)
assert(not d.editor.active)

-- The button asks without a thing, the table covers whatever else is open, and nobody is left behind it at the end.
d:press(key.tab)
d:step()
ben.nextTrade = nil
assert(d:layout().deal and d:reads("H   Handeln"))
d:press("H")
assert(d:last() == "trade ask " .. ida.id)
d:press(key.tab)
d.client.hud.device, d.client.hud.app = "elevator", "elevator"
s:trade(ida, "accept")
d:step()
assert(d:table() and not d.client.hud.device and #ben.trade.sides[ben].rows == 0)
s:put(ida, ida.x, ida.z + 30)
d:step()
d:step()
assert(not d.editor.active and inbox.aidNote.text:find("weit"))
s:put(ida, ida.x, ida.z - 30)

-- Under a menu the bar only tells. Nobody answers with a letter they are typing.
ida.nextTrade = nil
d:ida("trade ask " .. ben.id)
d.client.hud.device, d.client.hud.app = "phone", "home"
d:step(nil, 1)
d:press("J")
assert(ben.trade and not ben.trade.sides)
assert(not d:reads("Annehmen") and d:reads("Schließe erst das Menü"), d:screen())
d.client.hud:dismiss(true)
d:ida("trade close")

-- Two people around: a second menu asks who is meant, and strangers are directions there too.
s:put(s.doctor, ben.x + 1.2, ben.z)
d:step()
d:press(key.tab)
d:step()
ben.nextTrade = nil
d:press("H")
d:draw()
assert(#d:ui().menu.choices == 2 and d:offers("Ida Nord · Vor dir") and d:offers("Rechts von dir · 1,2 m"))
d:choose("Rechts")
assert(d:last() == "trade ask " .. s.doctor.id)
d:step()
assert(d:reads("Handel angefragt · Person rechts von dir") and not d:reads("Nora"))
d:press("N")

-- The menu keeps the people it opened with. Whoever steps in instead is never meant, and nobody left is no error.
d:step(nil, 5)
d:press(key.escape)
d:step()
ben.nextTrade = nil
s:put(s.doctor, ben.x + 40, ben.z)
d:press(key.tab)
d:step()
d:step()
d:click(d:field("haze"), 1)
s:put(ida, ben.x, ben.z - 40)
s:put(s.doctor, ben.x + 1.2, ben.z)
d:step()
d:choose("Handeln")
assert(d:last() == "trade ask " .. ida.id)
d:step()
assert(not ben.trade and d:reads("Geh näher heran"))
d:click(d:field("haze"), 1)
s:put(s.doctor, ben.x + 40, ben.z)
d:step()
d:choose("Zustecken")
d:choose("1 Stück")
d:step()
assert(d:last():find("^slip " .. s.doctor.id) and d:reads("Geh näher heran"))
s:put(ida, ben.x, ben.z - 1.2)
d:step()

-- A thing chosen for somebody else stays in the bags when another person is faster.
d:click(d:field("haze"), 1)
ida.nextTrade, ben.nextTrade, inbox.bait = nil, nil, nil
d:ida("trade ask " .. ben.id)
inbox.bait = {peer = s.doctor.id, kind = "pocket", slot = d:field("haze").slot, id = "haze"}
d:ui().menu = nil
d:step(nil, 1)
d:press("J")
d:step()
d:step()
assert(d:table() and not inbox.bait and #ben.trade.sides[ben].rows == 0)

-- Both read everything in a bag. Another thing in it is another row.
s:change(ida, function(e) Kit.pack(e, {water = 1, apple = 1, bread = 1, pistol = 1}) end)
s:trade(ida, "put " .. Kit.at(ida.economy.worn, "pack") .. " 0")
d:step(nil, 5)
assert(inbox.trade.theirs.rows[1].title:find("Pistole") and not inbox.trade.theirs.rows[1].title:find("weitere"))
local theirs = d:layout().theirs.rows[1]
d:step({x = theirs.cx, y = theirs.cy, move = true})
assert(d:reads("Pistole"))
s:change(ida, function(e) Kit.pack(e, {water = 1, apple = 1, bread = 1, crowbar = 1}) end)
s:trade(ida, "put " .. Kit.at(ida.economy.worn, "pack") .. " 0")
d:step(nil, 0.1)
assert(d:reads("Angebot geändert") and inbox.trade.theirs.rows[1].fresh)

-- Over the street the table ends while somebody types an amount: the next digit draws or uses nothing.
d:ida("trade close")
d:step()
d:press(key.escape)
d:step()
s:change(ben, function(e) e.quick = {"haze", "apple"} end)
ida.nextTrade = nil
d:ida("trade ask " .. ben.id)
d:step()
d:step(nil, 1)
d:press("J")
d:step()
d:step()
assert(d:table() and d:table().alone)
d:type("1")
d:ida("trade close")
count = #d.sent
d:step({key = ("2"):byte()}, 0.1)
d:step({key = ("2"):byte()}, 0.1)
assert(not d.editor.active and #d.sent == count)
d:step(nil, 1.1)

-- Somebody who passes out at such a table does not wake up in the wardrobe.
ida.nextTrade = nil
d:ida("trade ask " .. ben.id)
d:step()
d:step(nil, 1)
d:press("J")
d:step()
d:step()
assert(d:table() and d:table().alone)
inbox:receive("trade end busy")
inbox:receive("econ sleep 600")
d:step()
assert(inbox.paused and not d.editor.active)

-- Every sentence of the server has an answer, and nonsense changes nothing.
local phone = Inbox.new()
for _, reason in ipairs({"wait", "offline", "busy", "far", "invalid", "changed", "inside", "many", "funds", "empty"}) do
    phone.aidNote = nil
    phone:receive("trade refused " .. reason)
    assert(phone.aidNote, reason)
end
for _, reason in ipairs({"done", "closed", "declined", "timeout", "far", "busy", "offline"}) do
    phone:receive("trade open 4")
    phone.aidNote = nil
    phone:receive("trade end " .. reason)
    assert(phone.aidNote and not phone.trade, reason)
end
phone:receive("trade open 4")
phone:receive("trade failed full 4")
assert(phone.aidNote.text:find("^Die andere Person"))
phone:receive("trade failed full 3")
assert(phone.aidNote.text:find("^Du hast"))
phone:receive("trade failed error 0")
assert(phone.aidNote.text:find("Speichern"))
for _, text in ipairs({"trade table", "trade table 1 2 3", "trade", "trade sent x", "trade nonsense 1"}) do
    phone:receive(text)
end
assert(phone.trade.open and phone.trade.stamp == 0)
phone:receive("trade table 1 0 0 0 0\ntheirs\tunknown\t1\tEtwas Neues")
assert(phone.trade.theirs.rows[1].title == "Etwas Neues" and not phone.trade.theirs.rows[1].id)
d:close()
