local Game = require("games.linden")
local Editor = require("games.linden.editor")
local Look = require("games.linden.character.look")
local Scene = require("tests.gamemaster.scene")
-- What the client opens and keeps while somebody plays a guest: a free editor and a second phone.
local s = Scene.new()
local session = {managed = true, id = 1, game = Game, players = s.sim.players}
function session:action(data) self.sent = data end
local editor = Editor.new({name = "Test", hidden = true}, {})

local function sync(status)
    session.inbox = s:inbox(1)
    session.profile = Game.characters.parse(Game.characters.packet(s:player(1), status))
    editor:sync(session)
end

sync("ready")
local own, look = s:inbox(1), s:player(1).state.look
own:notify("Ida", "Nachricht", "thread", "123456")
editor:open(s:player(1))
assert(editor.active and editor.mode == "sheet")
s:direct("run notice all 0 5 Amt\tHallo", "started")
s:direct("run role 30 " .. look .. " Jonte Ahlers", "started")
s:wait(1)
sync("guest")
assert(not editor.active and editor.guest, "The clothes of the own figure close")
assert(s:inbox(1).shelf == own and #s:inbox(1).notices == 1 and s:inbox(1).notices[1].app == "announcement")

-- Face, body and every garment are open everywhere, and the server takes them over.
editor:open(s:player(1))
assert(editor.active and not editor.mode and not editor.rack and editor.page == 5)
editor:select(1)
editor:randomize()
editor:set("hair", Look.decode(look).hair % Look.limits.hair + 1)
editor:select(5)
editor:set("hat", 3)
local draft = Look.encode(editor.draft)
editor:save()
editor:sync(session)
assert(session.sent == "ch:" .. draft and editor.pending)
s.sim.tick = s.sim.tick + 10
assert(Game.characters.request(s.sim, s:player(1), session.sent) == "saved")
sync("saved")
assert(not editor.active and s:player(1).state.look == draft)

s:direct("stop role", "ended")
s:wait(1)
sync("returned")
local back = s:inbox(1)
assert(not editor.guest and s:player(1).state.look == look and back.number == own.number)
assert(#back.notices == 2, "The own events wait, and a valid announcement is there once")
editor:open(s:player(1))
assert(editor.mode == "sheet")
editor:finish()
