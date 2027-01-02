local Boxes = require("games.linden.tenancy.boxes")
local Gamepad = require("games.linden.gamepad")
local Input = require("tests.gamemaster.input")
local Menu = require("games.linden.gamemaster.menu")
local Orders = require("games.linden.gamemaster.orders")
local ui = Input.new()
local f, view = ui.f, ui.view
local master = f.sim.service.gamemaster
local running, notice, sky, role, scenes, log = 1, 2, 3, 4, 5, 6

local function roles(list)
    f:roles(f.sim.players[1], list)
    master:update()
end

local function open()
    ui:key(key.f5)
    assert(ui.menu and ui:shows("Spielleitung"))
end

-- Nobody else gets in, and the key does nothing without focus.
roles({moderation = true})
ui:key(key.f5)
assert(not ui.hud.device and #ui.sent == 0)
roles({gamemaster = true})
ui:step({key = key.f5, blur = true})
assert(not ui.hud.device)
ui:step({key = key.f5, shift = true})
assert(ui.menu and ui:last() == "view" and ui.consumed)
ui:key(key.f5)
assert(not ui.hud.device)
open()
ui:key(key.escape)
assert(not ui.hud.device)
open()
ui:click(ui.layout.back)
assert(not ui.hud.device)

-- With both roles the plain key keeps the menu of the server team.
roles({gamemaster = true, leadership = true})
ui:key(key.f5)
assert(ui.hud.admin and not ui.menu)
ui:key(key.f5)
ui:step({key = key.f5, shift = true})
assert(ui.menu and not ui.hud.admin)
ui:key(key.f5)
roles({leadership = true})
ui:step({key = key.f5, shift = true})
assert(ui.hud.admin and not ui.menu)
ui:key(key.f5)
roles({gamemaster = true})

-- An announcement. Typed letters stay in the field, although E, Q and the space bar have a meaning elsewhere.
open()
assert(ui:shows("Gerade läuft nichts."))
ui:tab(notice)
assert(ui:shows("Der Absender fehlt."))
local before = #ui.sent
ui:click(ui.layout.main)
assert(#ui.sent == before and ui:shows("Der Absender fehlt."))
ui:type("Hafenmeisterei Quermole")
assert(ui.menu.tab == notice and ui:shows("Hafenmeisterei Quermole"))
ui:key(key.enter)
ui:type("Der Pier ist gesperrt. Öffnung um fünf, heißer Tee für alle! ")
assert(ui.menu.tab == notice and ui.menu.at == 2 and #ui.sent == before)
ui:choose(3, "50 m um dich")
ui:choose(4, "10 min")
ui:key(key.enter)
ui:key(key.enter)
assert(#ui.sent == before and ui:shows("Zuerst unter Szenen eine Szene öffnen."))
ui:key(key.down)
ui:key(key.enter)
local entry = master.announcements.list[1]
assert(entry.order.place == "near" and entry.order.radius == 50 and entry.order.minutes == 10)
assert(entry.order.sender == "Hafenmeisterei Quermole" and entry.order.text:find("heißer Tee für alle!$"))
assert(ui:shows("Ausgelöst."))

-- The sky: each kind is an order of its own.
ui:tab(sky)
ui:choose(2, "Gewitter")
ui:choose(3, "Sofort")
ui:choose(4, "60 min")
ui:click(ui.layout.main)
assert(master.sky.active.weather.order.sky == "storm" and master.sky.active.weather.order.minutes == 60)
ui:choose(1, "Uhrzeit")
ui:choose(2, "23:30")
ui:key(key.right)
assert(ui:shows("00:00"))
ui:key(key.left)
ui:click(ui.layout.main)
assert(master.sky.active.clock.order.time == 1410 and master.sky.active.clock.order.fade == 0)
-- The wheel turns the choice below the pointer.
local area = ui.layout.cells[2].zone
ui:step({wheel = 1, x = area.cx, y = area.cy})
assert(ui:shows("23:00"))

-- Whatever runs can be ended. The row stays chosen while another one before it ends.
ui:tab(running)
assert(ui:shows("Uhrzeit · 23:30") and ui:shows("Wetter · Gewitter") and ui:shows("60:00"))
ui:key(key.up)
local chosen = ui.menu.id
assert(#ui.menu.page.rows == 3 and ui.menu.at == 3)
master.announcements.list[1].stop = f.sim.tick
master:update()
ui:step()
assert(ui.menu.at == 2 and ui.menu.id == chosen)
ui:key(key.enter)
assert(not master.sky.active[chosen] and ui:shows("Beendet."))
ui:click(ui.layout.main)
assert(not next(master.sky.active) and ui:shows("Gerade läuft nichts."))

-- Scenes. A new one opens at once and takes the orders of the forms.
ui:tab(scenes)
assert(ui:shows("Noch keine Szenen."))
ui:key(key.enter)
assert(ui:shows("Der Name fehlt."))
ui:type("Sturmnacht am Kai")
assert(ui.menu.tab == scenes)
ui:key(key.enter)
local scene = master.scenes.list[1]
assert(scene.name == "Sturmnacht am Kai" and ui:shows("Szene angelegt.") and ui:shows("Noch keine Schritte."))
ui:tab(notice)
assert(ui:shows("Szene: Sturmnacht am Kai"))
ui:click(ui.layout.extra)
assert(#scene.steps == 1 and ui:shows("In der Szene gemerkt."))
ui:tab(sky)
ui:click(ui.layout.extra)
ui:tab(role)
ui:type("Özlem Kaya")
ui:key(key.down)
ui:type("4x2")
assert(ui.menu.sheet.forms.role.rows()[2].field.value == "42")
ui:click(ui.layout.extra)
assert(#scene.steps == 3 and Orders.read(scene.steps[3]).name == "Özlem Kaya")
ui:tab(scenes)
assert(ui:shows("3 Schritte") and ui:shows("Gewählt"))
ui:row(2)
assert(ui:shows("3 von 10 Schritten") and ui:shows("Gastrolle · Özlem Kaya"))
ui:row(3)
ui:key(key.enter)
assert(master.sky.active.clock and ui:shows("Ausgelöst."))
ui:key(key.space)
assert(#scene.steps == 2 and ui:shows("Entfernt."))
-- Steps of another version can only be removed.
scene.steps[2] = "fireworks 3"
master.scenes:add(scene, "weather fog 0 5")
ui:key(key.f5)
open()
ui:tab(scenes)
ui:row(2)
ui:row(3)
before = #ui.sent
ui:key(key.enter)
assert(#ui.sent == before and ui:shows("Dieser Schritt ist hier unbekannt."))
ui.hold = true
ui:click(ui.layout.extra)
assert(ui:last() == "cut 1 2 fireworks 3")
ui.hold, ui.menu.pending = false, nil
table.remove(scene.steps, 2)
-- Deleting asks once more, and any other step takes that back.
ui:row(1)
ui:click(ui.layout.extra)
assert(ui:shows("Wirklich löschen?") and #master.scenes.list == 1)
ui:row(2)
ui:row(1)
ui:key(key.space)
assert(#master.scenes.list == 1)
ui:key(key.space)
assert(#master.scenes.list == 0 and ui:shows("Noch keine Szenen.") and ui:shows("Entfernt."))

-- Long lists turn pages.
for i = 1, 40 do master.scenes:create("Szene " .. i) end
for i = 1, 10 do master.scenes:add(master.scenes.list[40], "weather rain 60 " .. i) end
ui:key(key.f5)
open()
for _, size in ipairs({{560, 420}, {1280, 800}}) do
    ui.width, ui.height = unpack(size)
    ui:step()
    ui:tab(scenes)
    ui:key(key.up)
    assert(ui:shows("Szene 40") and ui.layout.page == ui.layout.pages and ui:shows("Neue Szene"))
    ui:click(ui.layout.more)
    assert(ui:shows("Szene 1") and ui.layout.page == 1)
    ui:click(ui.layout.previous)
    assert(ui.layout.page == ui.layout.pages)
    ui:row(1)
    ui:key(key.up)
    ui:key(key.enter)
    for i = 1, 10 do
        ui:key(key.down)
        assert(ui.menu.at == 1 + i and ui:shows("1 min Übergang · " .. i .. " min"))
    end
    ui:key(key.escape)
    assert(ui.menu and not ui.menu.inside)
end
ui:key(key.escape)
assert(not ui.hud.device)

-- Long texts stay inside both windows on every tab.
ui.width, ui.height = 560, 420
open()
ui:tab(notice)
ui.menu.sheet.forms.notice.rows()[1].field.value = ("W"):rep(32)
ui.menu.sheet.forms.notice.rows()[2].field.value = ("Ü"):rep(180)
ui.menu.sheet.forms.role.rows()[1].field.value = ("M"):rep(32)
ui:click(ui.layout.main)
for _, size in ipairs({{560, 420}, {1280, 800}, {900, 610}, {700, 1100}}) do
    ui.width, ui.height = unpack(size)
    ui:step()
    for tab = 1, 6 do
        ui:tab(tab)
        for _ = 1, 9 do ui:key(key.down) end
    end
end
ui.width, ui.height = 560, 420
ui:step()
ui:tab(log)
assert(ui:shows(os.date("%d.%m.%Y")) and ui:shows("Durchsage"))
assert(ui.layout.pages > 1)
ui:key(key.right)
assert(ui.layout.page == 2)

-- One request at a time, and a server that does not answer.
ui:tab(sky)
ui.hold, before = true, #ui.sent
ui:click(ui.layout.main)
ui:click(ui.layout.main)
assert(#ui.sent == before + 1 and ui:shows("Warte auf den Server"))
ui.menu.pending.at = clock.now() - Menu.patience - 1
ui:step()
assert(ui:shows("Keine Antwort vom Server.") and not ui.menu.pending)
ui.hold, ui.hurry = false, true
ui:click(ui.layout.main)
ui:click(ui.layout.main)
assert(ui:shows("Warte kurz"))
ui.hurry = false

-- Every status has a sentence.
for _, status in ipairs({"started", "ended", "created", "kept", "removed", "gone", "invalid", "full", "wait", "hurt",
                         "vehicle", "busy", "taken", "error", "place", "duty", "denied", "away", "main"}) do
    ui.menu:say(status)
    assert(ui.menu.note.text, status)
    ui:step()
end

-- A guest role. The figure and its phone change, which closes the menu.
ui:tab(role)
ui.menu.sheet.forms.role.rows()[1].field.value = "Özlem Kaya"
ui:click(ui.layout.main)
local guest = f.sim.players[1]
assert(guest.guest and guest.characterName == "Özlem Kaya" and guest.characterAge == 42 and not ui.hud.device)
ui:step()
open()
assert(ui:shows("Gastrolle · Özlem Kaya"))
ui:tab(role)
assert(ui:shows("42 Jahre") and ui:shows("Deine Rolle"))
ui:tab(scenes)
ui:row(2)
ui:tab(role)
guest.state.look = require("games.linden.editor.templates").codes[2]
ui:key(key.space)
assert(Orders.read(master.scenes.list[1].steps[1]).look == guest.state.look)
ui:key(key.enter)
assert(not f.sim.players[1].guest and f.sim.players[1].name == "Test" and not ui.hud.device)

-- Somebody else plays a role, which nobody can end for them.
local other = f:join(2, "Nora")
f:roles(other, {gamemaster = true})
master:update()
f.sim.tick = f.sim.tick + 30
f.sim.service:receive(other, "direct run role 30 " .. other.state.look .. " Hinnerk Brandt")
assert(f.sim.players[2].guest)
open()
for i, row in ipairs(ui.menu.page.rows) do if row.title:find("Hinnerk") then ui:row(i) end end
before = #ui.sent
ui:key(key.enter)
assert(#ui.sent == before and ui:shows("Das kann nur die Person selbst beenden."))

-- The pad turns the tabs even on a row with a field.
ui:tab(notice)
local used = Gamepad.used
Gamepad.used = function() return true end
ui:letter("E")
assert(ui.menu.tab == sky)
ui:letter("Q")
ui:letter("Q")
assert(ui.menu.tab == running)
Gamepad.used = used

-- Hiding starts and ends in the first tab. A hint without the menu reminds of it, and no other one offers a key that does
-- nothing now.
local home = {x = view.me.x, z = view.me.z}
local function offered()
    view.me.x, view.me.z = Boxes.point(Boxes[1].units[1], 0, 1)
    ui:step()
    local shown = ui:shows("Freie Garage")
    view.me.x, view.me.z = home.x, home.z
    return shown
end
ui:key(key.f5)
assert(offered())
open()
ui:key(key.space)
assert(f.sim.players[1].hidden and ui:shows("Ausgelöst.") and ui:shows("Unsichtbar"))
ui:key(key.f5)
ui:step()
assert(ui:shows("Niemand sieht oder hört dich") and not offered())
ui.hud:launch("phone", view)
assert(not ui.hud.device and view.inbox.police:current() == "Unsichtbar geht das nicht.")
open()
for i, row in ipairs(ui.menu.page.rows) do if row.id == "hide" then ui:row(i) end end
ui:key(key.enter)
f.sim.tick = f.sim.tick + 30
master:update()
ui:step()
assert(not f.sim.players[1].hidden and not ui:shows("Niemand sieht") and ui:shows("Unsichtbar werden"))

-- The menu closes with the role.
roles({})
assert(not view.inbox.direction)
ui:step()
assert(not ui.hud.device and not ui.hud.counter)
ui:key(key.f5)
assert(not ui.hud.device)
ui:close()
require("tests.gamemaster.phone")()
require("tests.gamemaster.alarm")
require("tests.gamemaster.editor")
