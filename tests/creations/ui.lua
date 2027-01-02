-- The tab for created articles with the keys and the mouse in the smallest and in a large window. The canvas of
-- tests/admin/input.lua refuses everything that leaves the window.
local Creations = require("games.linden.creations.inbox")
local Draw = require("games.linden.creations.draw")
local Fields = require("games.linden.creations.fields")
local Goods = require("games.linden.economy.goods")
local Input = require("tests.admin.input")
local Kit = require("tests.luggage")
local Numbers = require("games.linden.creations.numbers")
local Shelf = require("tests.creations.shelf")
local Signs = require("games.linden.creations.signs")
local reset = require("tests.creations.reset")
reset()
local shelf = Shelf.new()
local ui = Input.new(nil, shelf)
local register = ui.f.sim.service.creations.register
for _, name in ipairs({"triangle", "line", "arc", "circle"}) do overlay[name] = function() end end
-- A picture has coordinates of its own, so only its frame is checked.
local rect = overlay.rect
function overlay.push(x, y, scale)
    assert(x - 24 * scale >= 0 and y - 24 * scale >= 0 and x + 24 * scale <= ui.width and y + 24 * scale <= ui.height)
    overlay.rect = function() end
end
function overlay.pop() overlay.rect = rect end

local function articles() return ui.menu.articles end
local function shows(text)
    for label in pairs(ui.labels) do if label:find(text, 1, true) then return true end end
    return false
end
local function see(text)
    ui:step()
    ui:step()
    assert(shows(text), text)
end
-- The search waits for a moment after the last letter.
local real = clock.now
local ahead = 0
clock.now = function() return real() + ahead end
local function wait(seconds)
    ahead = ahead + seconds
    ui:step()
    ui:step()
end
local function down(times) for _ = 1, times do ui:key(key.down) end end
local function clear() for _ = 1, 210 do ui:key(key.backspace) end end

local function create(parts)
    ui:key(key.up)
    ui:key(key.up)
    see("Neuer Gegenstand")
    ui:key(key.enter)
    assert(articles().page == "form")
    ui:type(parts.name)
    ui:key(key.down)
    ui:type(parts.text or "")
    ui:key(key.down)
    clear()
    ui:type(parts.grams or "50")
    down(5)
    ui:key(key.down)
    ui:type(parts.note or "")
end

for _, size in ipairs({{560, 420}, {1280, 800}}) do
    ui.width, ui.height = unpack(size)
    ui:key(key.f5)
    ui:tab(8)
    wait(0.1)
    see(#register.list == 0 and "Noch keine eigenen Gegenstände." or "Neuer Gegenstand")

    -- Left and right change the value in the form and nowhere else the tab.
    local before = #register.list
    create({name = "Werbetasse", text = "Mit Möwe und Hafen, aus dem Café am Kai", grams = "300", note = "Mit Henkel?"})
    assert(articles().index == 9 and ui.menu.tab == 8)
    ui:key(key.up)
    ui:key(key.right)
    ui:key(key.up)
    ui:key(key.left)
    ui:key(key.up)
    ui:key(key.right)
    ui:key(key.up)
    ui:key(key.left)
    ui:key(key.right)
    ui:key(key.right)
    ui:key(key.up)
    ui:type("x")
    ui:key(key.backspace)
    ui:type("44")
    ui:key(key.tab)
    ui:step({key = key.tab, down = {[key.shift] = true}})
    ui:key(key.enter)
    local item = register.list[before + 1]
    assert(item.name == "Werbetasse" and item.grams == 300 and item.w == 4 and item.h == 3 and item.stack and item.note == "Mit Henkel?")
    assert(item.sign == "medal" and item.color == "grey" and item.state == "open")
    see("Angelegt")
    see("Werbetasse")
    assert(articles().page == "list" and articles().index == 1)

    -- Open it and take a piece. Then its size is final, its name is not.
    ui.me.economy.pocket.slots = {}
    ui:key(key.enter)
    see("neuaa" .. string.char(97 + before))
    ui:key(key.enter)
    see("Ins Inventar aufgenommen.")
    assert(Kit.count(ui.me.economy.pocket, Goods[item.index].id) == 1 and item.issued == 1)
    see("1 ausgegeben")
    down(1)
    ui:key(key.enter)
    assert(articles().page == "form" and articles().form.name.value == "Werbetasse")
    down(2)
    ui:type("9")
    ui:key(key.right)
    see("Steht fest")
    assert(articles().form.grams.value == "300")
    down(6)
    ui:key(key.right)
    down(2)
    ui:type(" 2")
    ui:key(key.enter)
    see("Gespeichert.")
    assert(item.name == "Werbetasse 2" and item.state == "planned" and item.revision == 2 and articles().page == "item")

    -- Somebody else was faster. What was typed stays, the rest is renewed.
    down(1)
    ui:key(key.enter)
    ui:type("3")
    local fields = {}
    for _, name in ipairs(Fields.order) do fields[name] = item[name] end
    fields.text, fields.state = "Neu beschrieben", "done"
    register:change(item, fields, {author = "Mira", account = "Mira"})
    ui:key(key.enter)
    see("Bestand aktualisiert")
    assert(articles().form.name.value == "Werbetasse 23" and articles().form.text.value == "Neu beschrieben" and item.name == "Werbetasse 2")
    ui:key(key.enter)
    see("Gespeichert.")
    assert(item.name == "Werbetasse 23" and item.text == "Neu beschrieben" and item.state == "done")

    -- Retiring takes a second press, and Escape takes it back.
    down(2)
    ui:key(key.enter)
    see("Keine neuen Stücke mehr?")
    ui:key(key.escape)
    assert(ui.menu and articles().page == "item" and not item.retired)
    ui:key(key.enter)
    ui:key(key.enter)
    see("Zurückgezogen")
    assert(item.retired)
    ui:key(key.up)
    ui:key(key.up)
    ui:key(key.enter)
    assert(item.issued == 1)
    -- Its log, from the page of the article and back.
    down(3)
    ui:key(key.enter)
    see("Zurückgezogen  ·  Werbetasse 23")
    down(1)
    assert(articles().log.rows[articles().index].detail == "Name: Werbetasse 23 (vorher: Werbetasse 2)")
    see("Name: Werbetasse 23")
    ui:key(key.escape)
    assert(articles().page == "item")
    ui:key(key.escape)
    assert(articles().page == "list" and ui.menu)
    ui:step()

    -- The inventory tab offers it only while it is not retired.
    ui:tab(2)
    local function offered()
        for _, entry in ipairs(ui.menu.list) do if entry.id == Goods[item.index].id then return true end end
        return false
    end
    assert(not offered())
    ui.f:admin(ui.me, ("goods restore %d %d"):format(item.index, item.revision), "restored")
    ui:step()
    ui:step()
    assert(offered() and ui.menu.list[1].title ~= "Mineralwasser")
    ui.f:admin(ui.me, ("goods retire %d %d"):format(item.index, item.revision), "withdrawn")
    ui:tab(8)

    -- A missing name and an impossible weight stay in the form.
    wait(0.1)
    create({name = "", grams = "0"})
    local sent = ui.sent
    ui:key(key.enter)
    see("Gib dem Gegenstand einen Namen.")
    ui:key(key.down)
    ui:type("Ring")
    ui:key(key.enter)
    see("Erlaubt: 1 bis 30000 g")
    assert(ui.sent == sent and #register.list == before + 1)
    ui:key(key.escape)
    wait(0.1)

    -- The longest texts fit everywhere.
    create({name = ("W"):rep(30), text = ("Wm "):rep(40), grams = "300001", note = ("Wm "):rep(80)})
    assert(Draw.names(articles())[9] == "note")
    ui:key(key.enter)
    see("Angelegt")
    item = register.list[before + 2]
    assert(#item.name == 24 and #item.text >= 78 and #item.note >= 198 and item.grams == 30000)
    ui:key(key.enter)
    see("ausgegeben")
    down(3)
    ui:key(key.enter)
    see("Angelegt  ·  WWW")
    ui:key(key.escape)
    ui:key(key.escape)
    ui:step()

    -- Search by the name or the code.
    ui:type("werbe")
    see("Liste wird geladen")
    wait(0.4)
    assert(#articles().list.rows == before / 2 + 1)
    ui:type("xyz")
    wait(0.4)
    see("Nichts gefunden.")
    for _ = 1, 8 do ui:key(key.backspace) end
    wait(0.4)
    assert(#articles().list.rows == #register.list)
    -- An answer that gets lost is asked for again.
    ui.hold = true
    ui:type("w")
    wait(0.4)
    ui.hold = false
    wait(4)
    assert(articles().question == nil and #articles().list.rows == #register.list)
    -- The mouse reaches everything as well.
    ui:row(2)
    assert(articles().page == "item")
    ui:click(ui.layout.back)
    assert(articles().page == "list" and ui.menu)
    local count = #Draw.entries(articles())
    ui:click(Draw.places(articles(), ui.layout, count)[count - 1])
    assert(articles().page == "form")
    ui:click(Draw.cells(articles(), ui.layout)[6])
    ui:click(Draw.cells(articles(), ui.layout)[6])
    assert(articles().form.stack.value == "1")
    ui:click(ui.layout.back)
    ui:click(ui.layout.back)
    assert(not ui.menu)
end

-- Slow answers. What the client has asked last arrives only after this.
local function deliver() ui.hold = false ui.f:admin(ui.me, ui.last:sub(11)) ui:step() ui:step() end
local function open()
    ui:key(key.f5)
    ui:tab(8)
    ui:step()
    ui:step()
end
-- The search finds less than what was chosen meanwhile.
open()
ui:type("xyz")
ui:key(key.up)
wait(0.4)
assert(#articles().list.rows == 0)
ui:key(key.enter)
assert(articles().page == "log")
ui:key(key.f5)

-- Somebody leaves the form before the server has saved it.
open()
ui:key(key.enter)
down(1)
ui:key(key.enter)
ui:type("!")
ui.hold = true
ui:key(key.enter)
ui:key(key.escape)
ui:key(key.escape)
assert(articles().page == "list")
local late = register.list[#register.list]
ui.f:admin(ui.me, ("goods edit %d %d %s"):format(late.index, late.revision, Fields.write(late)), "edited")
ui.hold = false
ui:step()
ui:step()
assert(articles().page == "list")

-- Somebody else renames what the search has found. The text in the form stays.
local one = register:create({name = "Tasse", text = "", grams = 1, w = 1, h = 1, stack = false, sign = "can", color = "blue", state = "open",
    note = ""}, {author = "Mira", account = "Mira"})
ui:type("tasse")
wait(0.4)
for i, entry in ipairs(Draw.entries(articles())) do if entry.item and entry.item.index == one.index then down(i - 1) break end end
ui:key(key.enter)
assert(articles().item.index == one.index)
down(1)
ui:key(key.enter)
ui:key(key.up)
ui:type("Lang bedacht")
local renamed = {}
for _, name in ipairs(Fields.order) do renamed[name] = one[name] end
renamed.name = "Becher"
register:change(one, renamed, {author = "Mira", account = "Mira"})
ui:key(key.enter)
see("Bestand aktualisiert")
assert(articles().page == "form" and articles().form.note.value == "Lang bedacht" and articles().form.name.value == "Becher")
ui:key(key.enter)
see("Gespeichert.")
assert(one.note == "Lang bedacht" and one.name == "Becher")
-- Back in the list the search counts again, also after a quick look at the log.
down(3)
ui:key(key.enter)
ui:key(key.escape)
ui:key(key.escape)
ui:step()
ui:step()
for _, row in ipairs(articles().list.rows) do assert(row.name:lower():find("tasse")) end
ui:key(key.f5)

-- Somebody else takes the first piece meanwhile. What is final now goes back, the text stays.
open()
register:create({name = "Dose", text = "", grams = 5, w = 1, h = 1, stack = false, sign = "can", color = "blue", state = "open", note = ""},
    {author = "Mira", account = "Mira"})
ui:key(key.f5)
open()
local tin = register.list[#register.list]
ui:key(key.enter)
down(1)
ui:key(key.enter)
ui:type(" 2")
down(3)
ui:key(key.right)
assert(articles().form.w.value == "2")
register:issue(tin, 1, {author = "Mira", account = "Mira"})
ui:key(key.enter)
see("Maße und Gewicht stehen")
assert(articles().form.w.value == "1" and articles().form.name.value == "Dose 2")
ui:key(key.enter)
see("Gespeichert.")
assert(tin.name == "Dose 2" and tin.w == 1)
-- And somebody else retires it between the question and the second press.
down(2)
ui:key(key.enter)
assert(articles().confirm)
register:retire(tin, true, {author = "Mira", account = "Mira"})
ui:key(key.enter)
ui:step()
ui:step()
assert(articles().item.retired and not articles().confirm)
ui:key(key.f5)

-- A new menu does not take the old answers for its own.
ui:key(key.f5)
ui:step()
ui.hold = true
ui:tab(8)
ui:step()
ui:step()
assert(not articles().list and articles().question)
deliver()
assert(#articles().list.rows == math.min(20, #register.list) and not articles().question)

-- New articles do not change what is chosen in the inventory tab.
ui:tab(2)
ui:key(key.down)
ui:key(key.down)
local chosen = ui.menu.list[ui.menu.index].id
ui.f:admin(ui.me, "goods new " .. Fields.write(renamed), "created")
ui:step()
assert(ui.menu.list[ui.menu.index].id == chosen and ui.menu.index == 4)
ui:key(key.f5)

-- More articles than one answer holds.
for i = 1, 30 do
    register:create({name = "Ware " .. i, text = "", grams = 1, w = 1, h = 1, stack = false, sign = Signs.list[i % 15 + 1].id,
        color = Signs.colors[i % 12 + 1].id, state = "open", note = ""}, {author = "Mira", account = "Mira"})
end
ui:key(key.f5)
ui:tab(8)
ui:step()
ui:step()
down(20)
see("Ältere anzeigen")
ui:key(key.enter)
ui:step()
ui:step()
assert(articles().before == #register.list + 2048 - 20 and articles().list.rows[1].index == #register.list + 2047 - 20)
ui:key(key.escape)
ui:step()
ui:step()
assert(articles().before == 0 and articles().list.rows[1].name == "Ware 30")
-- What is open is asked for by its number, also if the newest articles carry its code in their names.
local oldest = register.list[1]
for i = 1, 21 do
    register:create({name = Numbers.id(oldest.index) .. " " .. i, text = "", grams = 1, w = 1, h = 1, stack = false, sign = "box",
        color = "red", state = "open", note = ""}, {author = "Mira", account = "Mira"})
end
ui:type(oldest.name)
wait(0.4)
for i, entry in ipairs(Draw.entries(articles())) do if entry.item and entry.item.index == oldest.index then down(i - 1) break end end
ui:key(key.enter)
assert(articles().item.index == oldest.index)
-- Somebody else gives it free meanwhile. The refused order brings the new state.
local revision = oldest.revision
assert(oldest.retired)
register:retire(oldest, false, {author = "Mira", account = "Mira"})
down(2)
ui:key(key.enter)
ui:key(key.enter)
ui:step()
ui:step()
assert(articles().item.revision == revision + 1 and not articles().item.retired)
ui:key(key.f5)
open()

shelf.failed = true
ui:key(key.enter)
ui:key(key.enter)
see("Ohne Datenbank gesperrt.")
clock.now = real
ui:close()

-- Another figure keeps what the connection knows. A new connection forgets it until the server has said it again.
local Catalog = require("games.linden.admin.catalog")
local Inbox = require("games.linden.social.inbox")
reset()
local inbox, line = Inbox.new(), Fields.describe({index = 2048, name = "Alt", text = "", grams = 7000, w = 3, h = 2, stack = true, sign = "box",
                                                  color = "red"})
Creations.actions.goods(inbox, "goods\n" .. line)
local listed = Catalog.inventory(inbox)
assert(listed[1].title == "Alt" and Catalog.inventory(inbox) == listed)
Creations.actions.goods(inbox, "goods\n" .. line:gsub("Alt", "Neu"))
assert(Catalog.inventory(inbox)[1].title == "Neu" and #Catalog.inventory(inbox) == #listed)
local figure = Inbox.new()
figure:inherit(inbox)
assert(Goods.neuaaa.name == "Neu" and figure.created[1].good == Goods.neuaaa and Goods.neuaaa.w == 3)
local fresh = Inbox.new()
fresh:enter({})
assert(Goods.neuaaa.name == "Unbekannter Gegenstand" and Goods[2048].w ~= 3 and not fresh.created)
assert(Catalog.inventory(fresh) == Catalog.goods)
reset()
