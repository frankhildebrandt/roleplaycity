local Game = require("games.linden")
local Client = require("engine.client")
local Editor = require("games.linden.editor")
local Fixture = require("tests.economy.fixture")
local Kit = require("tests.luggage")
local Money = require("games.linden.economy.money")
local Needs = require("games.linden.economy.needs")
local Protocol = require("engine.protocol")
local Voice = require("engine.voice")

local f = Fixture.new()
local me, inbox = f:join(1, "Nora")
local peer = f:join(2, "Emil")
me.x, me.z, peer.x, peer.z = 0, 5, 1, 5
f:send(me, "offer 2")
f:send(peer, "agree " .. me.number)
local inputBefore, graphics, size, focus = input, overlay, window.size, window.focused
local event, width, height, labels = {}, 560, 420, {}
window.size = function() return width, height end
window.focused = function() return not event.blur end
input = {
    pressed = function(code) return code == event.key end, repeated = function() return false end,
    down = function() return false end,
    clicked = function(button) return button == (event.button or 0) and event.x ~= nil and not event.move end,
    mouse = function(button) return button == 0 and event.hold end, delta = function() return 0, 0 end,
    wheel = function() return event.wheel or 0 end, position = function() return event.x or 0, event.y or 0 end,
    command = function() return false end, codepoint = function() return event.text and table.remove(event.text,1) or 0 end,
}
local function noop() end
overlay = {rect = noop, glow = noop, clear = noop, line = noop, circle = noop,
           arc = noop, triangle = noop, push = noop, pop = noop}
local font = {}
function font:width(text, px) return #text * px * .52 end
function font:draw(text, x, y, px)
    labels[text] = true
    assert(x >= -1 and x+self:width(text, px) <= width+1 and y >= 0 and y+px <= height+1, text)
end
local editor = Editor.new({name = "Nora", hidden = true}, {serif = font, body = font, bold = font})
local session = {game = Game, id = 1, managed = true, inbox = inbox, host = {flush = noop}, world = f.sim.world}
session.players = Protocol.readSnapshot(Protocol.snapshot(f.sim, me), Game).players
session.profile = Game.characters.parse(Game.characters.packet(me, "ready"))
function session:action(data)
    assert(data:sub(1, 9) == "app econ ", data)
    self.sent = data
    if not self.hold then f:send(me, data:sub(5)) end
end
function session:move(x, z, run) assert(x == 0 and z == 0 and not run) end
local client = setmetatable({
    style = require("games.linden.client"), game = Game, editor = editor, session = session,
    voice = Voice.new(require("tests.devices").new(7)),
}, Client)
client.dispatch = function(action) client:action(action) end
editor:sync(session)

local function step(keys)
    event, labels = keys or {}, {}
    client:control(1/60)
    if editor.inventory then editor.inventory:draw() end
end
local function press(k) step({key = type(k) == "string" and string.byte(k) or k}) end
-- Coming from the street, the answer with the own things arrives a frame after the key.
local function enter() press(key.tab) step() end
-- Wait for the end of a meal while the inventory stays open.
local function finish() f:finish(me) step() end
local function click(area) step({x = area.cx, y = area.cy}) end
local function right(area) step({x = area.cx, y = area.cy, button = 1}) end
local function layout() return editor.inventory:layout() end
-- Choose an entry of the open menu by the beginning of its name.
local function command(name)
    local index
    for i, choice in ipairs(editor.inventory.menu.choices) do
        if choice.name:sub(1, #name) == name then index = index or i end
    end
    assert(index, name)
    local menu = require("games.linden.economy.ui.menu")
    click(menu.layout(editor.inventory.menu, layout()).rows[index])
end
-- The field of the open container that shows this article.
local function field(id)
    for _, cell in ipairs(layout().group.cells) do
        if cell.id == id then return cell end
    end
end
local function drag(source, target)
    step({x = source.cx, y = source.cy, hold = true})
    step({x = target.cx, y = target.cy, hold = true, move = true})
    assert(editor.inventory.drag and editor.inventory.drag.moved)
    step({x = target.cx, y = target.cy, move = true})
end
local function row(index) click(editor.inventory:layout().rows[index]) end
local function tab(index) click(editor.inventory:layout().tabs[index]) end
local function typeAmount(text) step({text = {text:byte(1, -1)}}) end

-- Opening the original wardrobe must not fetch finances or lose a draft when switching back.
press("P")
local Slots = require("games.linden.editor.slots")
local sheet = editor.rack
assert(sheet and not editor.inventory and not session.sent)
sheet:visit(Slots.of(3))
local draft = editor.draft
local Look = require("games.linden.character.look")
local coat = Look.neutral()
coat.outfit, coat.coat, coat.top = 8, 79, 23
local closet = editor.closet
editor.draft = coat
editor.closet = require("games.linden.closet").from(Look.encode(coat))
click(editor:layout().pockets)
assert(editor.inventory and labels["Hosentaschen"] and labels[Money.format(me.economy.cash)])
assert(layout().jacket.label == "Jacke schließen")
press("V")
assert(editor.draft.coatClosure == 2 and layout().jacket.label == "Jacke öffnen" and editor.draft.top == 23)
press("P")
assert(editor.rack == sheet and editor.draft.coatClosure == 2)
press(key.tab)
click(layout().jacket)
assert(editor.draft.coatClosure == 1 and editor.draft.coat == 79)
local state = session.players[session.id].state
editor.sheet.duty, state.duty = 1, 1
assert(not layout().jacket.label)
press("V")
assert(editor.draft.coatClosure == 1)
editor.sheet.duty, state.duty = nil, nil
editor.draft, editor.closet = draft, closet
press("P")
assert(editor.rack == sheet and sheet.slot == Slots.of(3) and not editor.inventory and editor.draft == draft)
-- Without a pack the bags show the pockets and the quick keys, nothing to buy and no price.
press(key.tab)
assert(not next(me.economy.worn.slots) and not labels["Rucksack"] and labels["Rücken"] and labels["Linke Hand"])
for _, size in ipairs({{1280, 800}, {560, 420}}) do
    width, height = size[1], size[2]
    for i, cell in ipairs(layout().cells) do
        assert(cell.kind == "pocket" or cell.kind == "quick" or cell.row)
        editor.inventory.page.row = i
        step()
        for text in pairs(labels) do assert(not text:find("Korn & Koje") and text ~= "25,00 EUR", text) end
    end
end
assert(#layout().group.cells == 31 - 1)
press(key.right)
press(key.enter)
assert(editor.inventory.page.kind == "bags")
editor.inventory.menu = nil
tab(3)
assert(labels["Keine Schlüssel"] and not labels["15,00 EUR"])
row(1)
assert(editor.inventory.page.kind == "keys")
-- The wallet gives directions away from a bank. A terminal offers no merchandise.
tab(2)
row(2)
assert(editor.inventory.page.kind == "locations" and #editor.inventory.rows == 7)
row(2)
assert(labels["Orte · Lindenkai"])
press(key.tab)
f:visit(me, "atmkai")
enter()
assert(editor.inventory.here == "atmkai" and labels["Bankservice"] and #editor.inventory.rows == 1)
row(1)
assert(labels["Geldbörse"] and editor.inventory.tab == 2)
press(key.tab)
me.x, me.z = 0, 5
enter()
press("E")
assert(labels["Bargeld geben"])
row(1)
row(1)
typeAmount("2,50")
assert(labels["Prüfen"] and labels["An Emil West"])
local balance = me.economy.cash
press(key.enter)
assert(labels["Bestätigen"] and labels["2,50 EUR"] and me.economy.cash == balance)
step({blur = true, key = key.enter})
assert(me.economy.cash == balance)
press(key.escape)
assert(me.economy.cash == balance)
press(key.enter)
click(editor.inventory:layout().next)
assert(me.economy.cash == balance - 250 and peer.economy.cash == balance + 250)
assert(labels["Zahlung bestätigt."])
press(key.tab)
assert(not editor.active and not editor.inventory)

width, height = 1280, 800
f:visit(me, "shop")
enter()
assert(labels["Bankservice"] and labels["Einkaufskorb"])
require("tests.economy.drag")(editor.inventory, session, me, step)
drag(layout().stock[4], layout().basket)
assert(not Kit.worn(me.economy, "back") and labels["25,00 EUR"])
click(layout().review)
session.hold = true
click(layout().bank)
local order = session.sent
assert(order:match(" cart shop bank 2500 00010$") and not Kit.worn(me.economy, "back"))
session.sent = nil
click(layout().bank)
press(key.enter)
assert(not session.sent)
session.hold = nil
f:send(me, order:sub(5))
step()
assert(Kit.worn(me.economy, "back") and labels["Gekauft und verstaut."])
tab(1)
assert(labels["Grundgehalt"])

-- A click on the back opens the pack with all its fields, a bag in the list takes what is dropped on it.
local pack = Kit.worn(me.economy, "back")
drag(field("water"), layout().places.back)
assert(session.sent:match(" drop pocket 1 worn 1$"))
pack = Kit.worn(me.economy, "back")
assert(Kit.count(pack, "water") == 1 and not field("water"))
click(layout().places.back)
assert(#layout().group.cells == 96 - 1 and field("water"))
local water = field("water")
drag({cx = water.cx, cy = water.y + water.h*.8}, layout().slots[96])
assert(Kit.at(Kit.worn(me.economy, "back"), "water"):match(" 84$"))
right(field("water"))
command("Umpacken")
command("Linke Hand")
assert(Kit.worn(me.economy, "left").id == "water" and not field("water"))
right(layout().places.left)
command("Umpacken")
command("Hosentaschen")
assert(Kit.count(me.economy.pocket, "water") == 1 and not Kit.worn(me.economy, "left"))

-- A bag changes its place as a whole. On the ground it stays within reach and opens like any other.
drag(layout().places.back, layout().places.right)
assert(Kit.worn(me.economy, "right").id == "pack" and not Kit.worn(me.economy, "back"))
drag(layout().places.right, layout().places.floor)
assert(not Kit.worn(me.economy, "right") and labels["Tasche abgelegt."])
session.players[1].x, session.players[1].z = me.x, me.z
step()
local ground = assert(layout().places[pack.key])
assert(ground.kind == "ground" and editor.inventory.container == "pocket")
click(ground)
step()
assert(layout().group.bag.key == pack.key)
click(layout().places.pocket)
drag(field("water"), layout().places[pack.key])
assert(not field("water") and not f.sim.players[1].economy.pocket.slots[1])
-- Somebody else moves things in the open bag. What was about to happen to the old field does not happen to the new one.
click(layout().places[pack.key])
step()
local px, pz = peer.x, peer.z
peer.x, peer.z = me.x, me.z
f.sim.interest:update(peer)
local function shuffle(to)
    f:action(peer, "view " .. pack.key, "ready")
    local state = inbox.economy.state
    f:action(peer, ("drop %s %s %d"):format(Kit.at(state.ground, "water"), pack.key, to), "moved",
        peer.economy.revision .. "." .. state.groundRevision)
    assert(inbox.economy.state.ground.slots[to], "The bag on the screen is old")
end
right(field("water"))
assert(editor.inventory.menu)
shuffle(40)
step()
assert(not editor.inventory.menu)
local from, to = field("water"), layout().places.pocket
step({x = from.cx, y = from.cy, hold = true})
step({x = to.cx, y = to.cy, hold = true, move = true})
assert(editor.inventory.drag.moved)
shuffle(1)
session.sent = nil
step({x = to.cx, y = to.cy, move = true})
step()
assert(not editor.inventory.drag and not session.sent and field("water"))
peer.x, peer.z = px, pz
f.sim.interest:update(peer)
click(layout().places.pocket)
right(layout().places[pack.key])
command("Aufheben")
pack = Kit.worn(me.economy, "back")
assert(pack and Kit.count(pack, "water") == 1)
step()
assert(not layout().places[pack.key])

-- A delayed answer must not submit another request, including when Enter is hit twice.
tab(2)
row(2)
for _, bad in ipairs({"-1", "+1", "1.0,2", "999999,999"}) do
    typeAmount(bad)
    assert(not labels["Prüfen"])
    for _ = 1, #bad do press(key.backspace) end
end
typeAmount("0,001")
assert(not labels["Prüfen"])
press(key.backspace)
press(key.backspace)
typeAmount("5")
assert(labels["Prüfen"])
press(key.enter)
session.hold = true
press(key.enter)
local held = session.sent
assert(held:match(" deposit 5$") and labels["Warte auf den Server ..."])
session.sent = nil
press(key.enter)
assert(not session.sent)
session.hold = nil
f:send(me, held:sub(5))
editor:sync(session)
step()
assert(labels["Zahlung bestätigt."] and me.economy.cash == balance-255)
row(4)
row(1)
typeAmount("10")
press(key.enter)
assert(labels["Bestätigen"])
f.sim:leave(peer.id)
step()
assert(not labels["Bestätigen"])
press(key.enter)
assert(not session.sent)
press(key.tab)
f:visit(me, "motel")
enter()
click(layout().stock[1])
click(layout().review)
click(layout().cash)
assert(me.economy.locker)
row(1)
assert(labels["Schließfach"] and layout().group.bag.key == "locker" and not layout().slots[1].id)
click(layout().places.pocket)
drag(field("bread"), layout().places.locker)
assert(Kit.count(me.economy.locker, "bread") == 1)
click(layout().places.locker)
session.sent = nil
drag(field("bread"), layout().quick[2])
assert(not session.sent and layout().quick[1].count == 0)
press("P")
assert(not editor.inventory and editor.rack)
press("P")
assert(not editor.active)

-- All six choices and the receipt must fit a small window, even with a full basket.
width, height = 560, 420
me.x, me.z = 67.22, 13064.6
enter()
assert(editor.inventory.here == "smokehall" and #layout().stock == 6)
for i = 1, 6 do click(layout().stock[i]) end
local receipt = layout()
assert(#receipt.lines == 6 and receipt.lines[6].y + receipt.lines[6].h < receipt.totalY)
click(receipt.clear)
local cash = me.economy.cash
click(layout().stock[6])
click(layout().review)
click(layout().cash)
assert(me.economy.cash == cash - 800 and Kit.count(me.economy.pocket, "smokespindle") == 1)
f:action(me, "use " .. Kit.at(me.economy.pocket, "smokespindle"), "used")
press(key.tab)

-- A second intoxicant warns and defaults to cancelling. After recovery the wardrobe draft still exists.
width, height = 560, 420
f:visit(me, "kneipe")
enter()
click(layout().stock[1])
click(layout().stock[1])
click(layout().review)
click(layout().cash)
assert(Kit.count(me.economy.pocket, "beer") == 2)
tab(1)
right(field("beer"))
command("Trinken")
assert(labels[require("games.linden.economy.notices").started] and not me.economy.effect)
finish()
assert(me.economy.effect == "beer" and Kit.count(me.economy.pocket, "beer") == 1)
right(field("beer"))
command("Trinken")
assert(labels["Aktiver Rausch"] and labels["Trotzdem konsumieren"])
press(key.enter)
assert(Kit.count(me.economy.pocket, "beer") == 1 and not labels["Aktiver Rausch"])
right(field("beer"))
command("Trinken")
row(2)
finish()
assert(me.economy.risk == Needs.delay and not field("beer"))
local hud = require("games.linden.hud").new(editor.fonts, noop)
assert(labels["Überdosis. Du wirst gleich bewusstlos!"])
labels = {}
hud:notice(inbox, editor)
assert(not next(labels))
hud:notice(inbox)
assert(labels["Überdosis. Du wirst gleich bewusstlos!"])
-- Subtracting these fractional timestamps leaves the one-minute boundary just above 60.
local realTime, now = clock.now, 0.001
clock.now = function() return now end
inbox:receive("econ sleep 601")
assert(not inbox.paused)
f:advance(Needs.delay)
editor:sync(session)
assert(inbox.paused and not editor.inventory)
hud.device, client.hud = "phone", hud
session.sent = nil
press(key.tab)
press("P")
assert(editor.active and not editor.inventory and not session.sent and not hud.device)
local function notice(expected)
    labels = {}
    hud:notice(inbox)
    assert(labels[expected], expected)
end
notice("Bewusstlos · Du wachst automatisch auf · 2:00 min")
now = now + 60
f:advance(60)
notice("Bewusstlos · Du wachst automatisch auf · 1:00 min")
now = now + 59.99
notice("Bewusstlos · Du wachst automatisch auf · 0:01 min")
now = now + 0.01
notice("Bewusstlos · Du wachst automatisch auf · 0:00 min")
assert(inbox.paused)
f:advance(60)
notice("Du bist wieder bei Bewusstsein.")
client.hud, clock.now = nil, realTime
press("P")
assert(not editor.active)
input, overlay, window.size, window.focused = inputBefore, graphics, size, focus
