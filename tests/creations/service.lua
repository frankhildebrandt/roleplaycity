-- Creating, changing, retiring and issuing articles: who may do it, what everybody sees, and that no money comes from it.
local Codec = require("games.linden.economy.codec")
local Fields = require("games.linden.creations.fields")
local Fixture = require("tests.admin.fixture")
local Game = require("games.linden")
local Goods = require("games.linden.economy.goods")
local Kit = require("tests.luggage")
local Numbers = require("games.linden.creations.numbers")
local Protocol = require("engine.protocol")
local Record = require("games.linden.economy.record")
local Shelf = require("tests.creations.shelf")
local reset = require("tests.creations.reset")
reset()
local shelf = Shelf.new()
local f, p, inbox, server = Fixture(nil, shelf)
local ben, bens = f:join(2, "Ben")
local register = f.sim.service.creations.register

local function form(parts)
    local item = {name = "Werbetasse", text = "Mit Möwe", grams = 300, w = 1, h = 2, stack = false, sign = "can", color = "blue",
                  state = "open", note = "Modell mit Henkel?"}
    for key, value in pairs(parts or {}) do item[key] = value end
    return Fields.write(item)
end
local function goods(action, status, player) return f:admin(player or p, "goods " .. action, status) end
local function create(parts, status) return goods("new " .. form(parts), status) end
local function ask(kind, detail, player)
    f.inbox[(player or p).id].creations = nil
    goods(("%s 7 %s"):format(kind, detail), nil, player)
    local answer = f.inbox[(player or p).id].creations
    assert(not answer or answer[kind].request == 7)
    return answer and answer[kind]
end
-- A long text with a long gap is refused before anybody trims it.
local started = clock.now()
for _ = 1, 20 do create({name = "x" .. (" "):rep(7000) .. "x"}, "invalid") end
assert(clock.now() - started < 1)
-- The laboratory has neither a service nor articles of its own, but it grants the others and money.
assert(require("games.linden.admin.service").execute({players = {}}, p, "goods list 1 0 ") == "offline")
assert(require("games.linden.admin.grants").apply({players = {}}, p, ("item %d neuaaa"):format(p.economy.revision)) == "offline")
local function issue(status, id) return f:admin(p, ("item %d %s"):format(p.economy.revision, id or "neuaaa"), status) end

-- Everybody learns the article at once, but not who created it or what shall become of it.
f.sent = {}
create(nil, "created")
for _, message in ipairs(f.sent) do
    if message[1] == ben.id then
        assert(message[2]:match("^goods\n") and not message[2]:find("Henkel") and not message[2]:find("West") and not message[2]:find("open"))
    end
end
local good = Goods.neuaaa
assert(good.index == 2048 and good.name == "Werbetasse" and good.text == "Mit Möwe" and good.grams == 300 and good.h == 2)
assert(good.price == 0 and good.created and not good.stack and good.sign == "can")
assert(bens.created[1].good == good and inbox.created[1].index == 2048 and not bens.creations)

-- Nobody without the role gets through, whatever the admission said before.
local list = ask("list", "0 ")
assert(#list.rows == 1 and list.rows[1].author == "Test West" and list.rows[1].note == "Modell mit Henkel?" and not list.more)
f:roles(ben, {support = true, moderation = true, development = true})
local before = #shelf.jobs
for _, request in ipairs({"new " .. form(), "edit 2048 1 " .. form({name = "X"}), "retire 2048 1", "restore 2048 1", "list 7 0 ", "log 7 0 0"}) do
    goods(request, nil, ben)
    f:send(ben, "goods " .. request)
    f:send(ben, "admin goods " .. request)
end
f:admin(ben, "item " .. ben.economy.revision .. " neuaaa")
assert(#shelf.jobs == before and not bens.creations and #register.list == 1 and not bens.admin)
server.admissions.records[p.id].roles = {support = true}
goods("new " .. form(), "off")
assert(#register.list == 1)
f:roles(p, {leadership = true})
local unconscious = p.economy.rest
p.economy.rest = 5
goods("new " .. form(), "busy")
p.economy.rest = unconscious

-- Broken and oversized input changes nothing.
local long = {name = ("ä"):rep(Fields.name + 1), text = ("x"):rep(Fields.text + 1), note = ("x"):rep(Fields.note + 1)}
for _, parts in ipairs({{name = ""}, {name = "   "}, {name = long.name}, {text = long.text}, {note = long.note}, {name = "a\nb"},
    {name = "Zeichen €"}, {text = "a\rb"}, {grams = 0}, {grams = 30001}, {grams = "1e3"}, {grams = "-5"}, {w = 0}, {w = 9}, {h = 7}, {h = "x"},
    {sign = "crown"}, {sign = ""}, {color = "gold"}, {state = "closed"}, {name = "a\tb"}}) do
    create(parts, "invalid")
end
for _, request in ipairs({"", "new", "new ", "new x", "edit", "edit 2048", "edit 2049 1 " .. form(), "edit 1 1 " .. form(), "retire 99999 1",
    "retire 2048 1 x", "list", "list 1", "list 1 x", "log 1 2", "log 1 2 x", "list 1 0 " .. ("x"):rep(40), "drop 2048", "delete 2048 1", "issue 2048"}) do
    goods(request, "invalid")
end
goods("new " .. ("x"):rep(Protocol.serviceLimit))
f:admin(p, "cash " .. ("0"):rep(70))
assert(#shelf.jobs == before and #register.list == 1)
local widest = form({name = ("ä"):rep(Fields.name), text = ("ä"):rep(Fields.text), note = ("ä"):rep(Fields.note)})
goods("new " .. widest, "created")
assert(Goods.neuaab.name == ("ä"):rep(Fields.name) and #ask("list", "0 ").rows == 2)

-- Nobody takes a piece before the article is safe, or while the database is away.
shelf.slow = true
create({name = "Flugblatt", grams = 5, h = 1, stack = true, sign = "paper"}, "created")
issue("unsaved", "neuaac")
register.byIndex[2050].job.done = true
shelf.slow = nil
shelf.failed = true
issue("offline")
create(nil, "offline")
goods("edit 2048 1 " .. form({name = "X"}), "offline")
goods("retire 2048 1", "offline")
assert(ask("list", "0 ").rows[1].name == "Flugblatt" and Goods.neuaaa.name == "Werbetasse")
shelf.failed = nil
issue("invalid", "neuaad")
issue("invalid", "neuzzz")
f.store.failed = true
issue("error")
f.store.failed = nil
assert(register.byIndex[2048].issued == 0)
p.economy.pocket.slots = {}
issue("added")
for _ = 1, 3 do issue("added", "neuaac") end
assert(Kit.count(p.economy.pocket, "neuaaa") == 1 and p.economy.pocket.slots[2].count == 3)
list = ask("list", "0 werbe")
assert(#list.rows == 1 and list.rows[1].issued == 1 and #ask("list", "0 neuaac").rows == 1 and #ask("list", "0 nichts").rows == 0)

-- Names and descriptions stay open. Size, weight and stacks are final with the first piece, the rest of a change is lost then.
goods("edit 2048 1 " .. form({name = "Hafentasse", text = "", state = "planned"}), "edited")
assert(Goods.neuaaa == good and good.name == "Hafentasse" and good.text == "" and bens.created[3].good.name == "Hafentasse")
goods("edit 2048 1 " .. form({name = "Zu spät"}), "changed")
for _, parts in ipairs({{grams = 301}, {w = 2}, {h = 1}, {stack = true}}) do
    parts.name = "Nein"
    goods("edit 2048 2 " .. form(parts), "fixed")
end
assert(good.name == "Hafentasse" and good.grams == 300)
goods("edit 2049 1 " .. form({name = "Kiste", grams = 9000, w = 8, h = 6}), "edited")
assert(Goods.neuaab.w == 8 and Goods.neuaab.grams == 9000)
before = #shelf.jobs
goods("edit 2049 2 " .. form({name = "Kiste", grams = 9000, w = 8, h = 6}), "edited")
assert(#shelf.jobs == before and register.byIndex[2049].revision == 2)

-- It works like all other goods, but nobody uses it up, buys it or sells it.
local bag = Kit.pack(p.economy, {})
f:action(p, "drop pocket 1 " .. bag.key .. " 0", "moved")
f:action(p, "drop " .. bag.key .. " 1 worn 3", "moved")
f:action(p, "drop worn 3 pocket 1", "moved")
f:action(p, "use pocket 1", "inert")
f:action(p, "bind 1 neuaaa", "bound")
f:action(p, "quick 1", "inert")
f:visit(p, "threetides")
local cash = p.economy.cash + p.economy.bank
f:action(p, "pawn pocket 1", "invalid")
f:action(p, "buy neuaaa cash", "unavailable")
for _, site in pairs(require("games.linden.economy.places")) do
    for _, id in ipairs(type(site) == "table" and site.stock or {}) do assert(not Numbers.index(id)) end
end
assert(p.economy.cash + p.economy.bank == cash and Kit.count(p.economy.pocket, "neuaaa") == 1)

-- Retired: no new pieces, the old ones stay, and it can be taken back.
goods("retire 2048 1", "changed")
goods("retire 2048 2", "withdrawn")
issue("retired")
assert(Kit.count(p.economy.pocket, "neuaaa") == 1 and bens.created[3].retired and Goods.neuaaa.name == "Hafentasse")
goods("restore 2048 3", "restored")
issue("added")

-- The log knows every step, person and amount.
local log = ask("log", "0 2048")
local deeds = {}
for i, entry in ipairs(log.rows) do
    deeds[i] = entry.deed
    assert(entry.good == 2048 and entry.author == "Test West" and entry.account == "Test" and math.abs(entry.at - clock.unix()) < 60)
end
assert(table.concat(deeds, " ") == "issued restored retired changed issued created" and log.rows[1].amount == 1)
assert(log.rows[4].detail:find("Name: Hafentasse (vorher: Werbetasse)", 1, true) and log.rows[4].detail:find("Stand: Modell geplant", 1, true)
    and log.rows[4].detail:find("Beschreibung: leer (vorher: Mit Möwe)", 1, true) and not log.rows[4].detail:find("Gewicht"))
for _, text in ipairs({"Werbetasse", "Mit Möwe", "300 g", "Höhe: 2", "Stapelbar: nein", "Dose", "Blau", "Offen", "Modell mit Henkel?"}) do
    assert(log.rows[6].detail:find(text, 1, true), text)
end
assert(#ask("log", "0 0").rows > 6 and #ask("log", "1 0").rows == 0)

-- Long lists come in pages without gaps, also with the longest texts.
for _ = 1, 45 do goods("new " .. widest, "created") end
for _, kind in ipairs({"list", "log"}) do
    local found, from, last = 0, 0, math.huge
    repeat
        local page = ask(kind, from .. (kind == "log" and " 0" or " "))
        for _, entry in ipairs(page.rows) do
            local id = entry.index or entry.id
            assert(id == last - 1 or last == math.huge)
            found, last = found + 1, id
        end
        from = last
    until not page.more
    assert(found == (kind == "list" and 48 or register.log.serial), kind)
end

-- Who joins later knows every article before the first bag arrives.
f.sent = {}
local cleo = f:join(3, "Cleo")
local known, first = 0, nil
for i, message in ipairs(f.sent) do
    assert(#message[2] < 16000)
    if message[1] == cleo.id and message[2]:match("^goods\n") then known = known + select(2, message[2]:gsub("\n", "")) end
    if message[1] == cleo.id and message[2]:match("^econ ") then first = first or known end
end
assert(known == 2 * 48 and (not first or first >= 48) and #f.inbox[3].created == 48)

-- The numbers end one day, and none comes back.
local last = register.list[#register.list]
last.index = Numbers.last
create(nil, "exhausted")
last.index = 2048 + 47
assert(Codec.encode({id = "neudat", count = 1}) == "__1")

-- Without a database nobody can create anything that a restart would forget. Pieces in the bags remain.
local code = assert(Record.encode(p.economy))
reset()
local g, mira = Fixture()
for _, request in ipairs({"new " .. form(), "edit 2048 1 " .. form(), "retire 2048 1"}) do g:admin(mira, "goods " .. request, "offline") end
g:admin(mira, "item " .. mira.economy.revision .. " neuaaa", "invalid")
mira.economy = assert(Record.decode(code))
assert(Record.encode(mira.economy) == code and g:action(mira, "view", "ready").pocket.slots[1].id == "neuaaa")
assert(Game.profile.encode(mira) and Goods.neuaaa.name == "Unbekannter Gegenstand")
reset()
