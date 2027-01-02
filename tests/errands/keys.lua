-- The keys and the board on the screen, without a picture.
local Scene = require("tests.errands.scene")
local Handle = require("games.linden.handle")
local Service = require("games.linden.service")
local s = Scene.new()
local nora, inbox = s.f:join(1, "Nora")
local world = s.f.sim.world
local function deed() return Handle.at({me = nora, world = world, inbox = inbox, players = s.f.sim.players}) end

-- F hands over at the recipient and nowhere else, and E still opens the counter there.
s:board(nora)
s:ask(nora, "take klinthospital", "taken klinthospital")
assert(deed() == "take")
s:visit(nora, "klinthospital")
assert(deed() == "deliver")
assert(Service.at(world, nora, {managed = true, players = s.f.sim.players, inbox = inbox}) == "pockets")
s:visit(nora, "threetides")
assert(deed() ~= "deliver")

-- A parcel on the ground is picked up with F, but nobody looks inside with E.
s:put(nora, 84, 13040)
nora.yaw = 0
s.f:action(nora, "lay worn 3", "laid")
s.f.sim.service:look()
local front = require("games.linden.ground.front")(world, nora, inbox)
assert(front and front.spot.id == "parcel" and deed() == "lift")
assert(not Service.at(world, nora, {managed = true, players = s.f.sim.players, inbox = inbox}))

-- Its recipient is known on the ground as well, and in front of the board the same line tells how to pick it up.
s:pass()
local known = inbox.errands.known[front.key]
assert(known and known.id == "klinthospital" and #inbox.errands.goals == 0)
assert(require("games.linden.economy.ui.items").detail({inbox = inbox}, {id = "parcel", key = front.key}) == "Für " .. known.name)
local sealed = setmetatable({state = {}, container = "pocket"}, {__index = require("games.linden.economy.ui")})
sealed:look({id = "parcel", kind = "ground", key = front.key})
assert(sealed.container == "pocket" and not sealed.request)

-- The board: open with E, choose with the arrows, and out again.
local event, size = {}, {1280, 800}
input = setmetatable({pressed = function(code) return code == event.key end, clicked = function() return event.x ~= nil end,
    position = function() return event.x or 0, event.y or 0 end}, {__index = input})
window.size = function() return size[1], size[2] end
window.focused = function() return true end
local texts = {}
local font = {width = function(_, text, px) return #text * px * 0.52 end, draw = function(_, text) texts[#texts + 1] = text end}
local silent = function() end
overlay = {rect = silent, push = silent, pop = silent, circle = silent, line = silent}
local hud = {fonts = {bold = font, body = font, serif = font}}
function hud:send(message) s.f:send(nora, message) end
function hud:dismiss() self.closed = true end
s:pass()
s:board(nora)
local view = {me = nora, inbox = inbox, world = world}
local menu = require("games.linden.errands.panel").open(hud, view)
menu:draw()
assert(#inbox.errands.offers == 4 and menu.buttons[inbox.errands.offers[1].goal.id] and not menu.buttons.BACK)
event = {key = key.down}
menu:control(view)
event = {key = key.enter}
local second = inbox.errands.offers[2].goal.id
menu:control(view)
assert(inbox.errands.carried[second] == 1)
event, texts = {}, {}
menu:draw()
local box = menu.buttons.BACK
event = {x = box.cx, y = box.cy}
menu:control(view)
assert(#inbox.errands.goals == 0 and not hud.closed)
event = {key = key.escape}
menu:control(view)
assert(hud.closed)

-- With a parcel the map opens on the recipient and offers no fast travel. "Entfernen" shows the whole island again.
local Hud, Map = require("games.linden.hud"), require("games.linden.map")
local screen = setmetatable({map = Map.new(hud.fonts), send = silent}, {__index = Hud})
s:ask(nora, "take kcpd", "taken kcpd")
view = {me = nora, inbox = inbox, world = world, players = s.f.sim.players}
screen:show("map", view)
assert(screen.map.pin and screen.map.pin.name == "KCPD" and screen.map:obstacle(nora):find("Paket"))
screen:show("map", view, nil, false)
assert(not screen.map.pin and screen.map:obstacle(nora))
s:ask(nora, "back", "offers")
screen:show("map", view)
assert(not screen.map.pin and not screen.map:obstacle(nora))
