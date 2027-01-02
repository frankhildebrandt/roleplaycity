local Editor = require("games.linden.editor")
local Game = require("games.linden")
local Holdings = require("tests.holdings")
local Input = require("tests.gamemaster.input")
local Protocol = require("engine.protocol")
local Session = require("engine.client.session")
-- Somebody from the team at the keyboard: the menu with a single tab, the registration of a new figure and the way back.
local ui = Input.new()
local f, view = ui.f, ui.view
local cast = f.sim.service.cast

local function roles(list)
    f:roles(f.sim.players[1], list)
    cast:update()
    f.sim.service.gamemaster:update()
end
local function open()
    ui:key(key.f5)
    assert(ui.menu)
end

roles({})
ui:key(key.f5)
assert(not ui.hud.device and not ui.hud.admin)
roles({team = true})
open()
assert(#ui.menu.tabs == 1 and ui:shows("Figuren") and not ui:shows("Durchsage") and #ui.sent == 0)
assert(ui:shows("Neue Figur") and ui:shows("Test West") and ui:shows("Hauptcharakter") and ui:shows("Du"))
ui:row(2)
ui:key(key.enter)
assert(ui:shows("Diese Figur spielst du gerade.") and f.sim.players[1].characterName == "Test West")
ui:row(1)
assert(ui:shows("Anlegen"))
ui:key(key.enter)
local draft = f.sim.players[1]
assert(not draft.created and draft.account == "Test" and not ui.hud.device, "The menu belongs to the old figure")

-- The registration offers the way back instead of the exit.
local session = {managed = true, id = 1, game = Game, players = f.sim.players, inbox = f.inbox[1]}
function session:action(data) self.sent = data end
session.profile = Game.characters.parse(Game.characters.packet(draft, "figure"))
local editor = Editor.new({name = "Test", hidden = true}, {})
editor:sync(session)
assert(editor.active and editor.form and editor.form:others())
editor.form:back()
editor:sync(session)
assert(session.sent == "app figure back" and not editor.leave)

-- A server that keeps the figure says so. Unless it only asks for a moment, the way leads out of the game.
local figures = session.inbox.cast
figures.note, figures.answer = "wait", figures.answer + 1
editor:sync(session)
assert(editor.form.error:find("Warte kurz", 1, true) and editor.form:others())
figures.note, figures.answer = "place", figures.answer + 1
editor:sync(session)
assert(editor.form.error:find("geht gerade nicht", 1, true) and not editor.form:others())
editor.form.stuck = nil
session.inbox.cast.figures = {{here = true}}
assert(not editor.form:others())
editor.form:back()
assert(editor.leave, "Without another figure the way leads out of the game")
editor:finish()

-- Starting over keeps the choice, because the server does not send it again.
local connection = setmetatable({managed = true, id = 1, game = Game, inbox = session.inbox}, Session)
connection:receive(Protocol.events, Game.characters.packet(f.sim.players[1], "reset"))
assert(connection.inbox ~= session.inbox and connection.inbox.cast == figures)

f.sim.tick = f.sim.tick + 61
assert(Game.characters.request(f.sim, draft, ("start 41 %s Mila Sand"):format(Holdings.basic(draft.state.look))) == "saved")
cast:join(f.sim.players[1])
f.sim.tick = f.sim.tick + 61
open()
assert(ui:shows("Mila Sand") and ui:shows("Nebenrolle"))
ui:row(3)
ui:click(ui.layout.extra)
assert(ui:shows("Das ist jetzt dein Hauptcharakter.") and cast:lead("Test") == f.sim.players[1].name)
ui:row(2)
f.sim.players[1].rental = {}
f.sim.tick = f.sim.tick + 61
ui:click(ui.layout.main)
assert(ui:shows("Gib zuerst deinen Miet") and f.sim.players[1].characterName == "Mila Sand")
f.sim.players[1].rental = nil
f.sim.tick = f.sim.tick + 61
ui:click(ui.layout.main)
assert(f.sim.players[1].characterName == "Test West" and not ui.hud.device)

-- Many figures with long names fill several pages inside both windows.
for i = 3, 150 do cast.accounts.Test[i] = {number = i, key = "neben-" .. i, name = ("W"):rep(28) .. " " .. i} end
roles({})
ui:step()
assert(not view.inbox.cast)
roles({team = true})
for _, size in ipairs({{560, 420}, {1280, 800}}) do
    ui.width, ui.height = unpack(size)
    open()
    ui:key(key.up)
    assert(ui:shows(" 150") and ui.layout.page == ui.layout.pages)
    ui:key(key.f5)
end

-- Game masters of the team have both, and losing the team takes only its tab away.
roles({team = true})
open()
local asked = #ui.sent
roles({team = true, gamemaster = true})
ui:step()
assert(#ui.sent == asked + 1 and ui:last() == "view" and ui:shows("Neue Figur"), "The tools load into the open menu")
assert(#ui.menu.tabs == 7 and ui:shows("Spielleitung"))
ui:tab(7)
assert(ui:shows("Neue Figur"))
roles({gamemaster = true})
ui:step()
ui:step()
assert(ui.menu and #ui.menu.tabs == 6 and not ui:shows("Neue Figur"))
roles({})
ui:step()
assert(not ui.hud.device)
roles({team = true, leadership = true})
ui:key(key.f5)
assert(ui.hud.admin and not ui.menu)
ui:key(key.f5)
ui:step({key = key.f5, shift = true})
assert(ui.menu and not ui.hud.admin)
ui:close()
