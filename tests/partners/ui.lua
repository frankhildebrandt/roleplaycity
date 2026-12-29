local fixture = require("tests.partners.fixture")
local Gestures = require("games.linden.gestures")
local Layout = require("games.linden.gestures.layout")
local Menu = require("games.linden.partners.menu")
local Prompt = require("games.linden.partners.prompt")
local Hud = require("games.linden.hud")
local Items = require("games.linden.economy.ui")
local Catalog = require("games.linden.partners.catalog")
local before, drawing, size, focus = input, overlay, window.size, window.focused
local event, width, height, labels = {}, 560, 420, {}
window.size = function() return width, height end
window.focused = function() return not event.blur end
input = {
    pressed = function(code) return code == event.key end, repeated = function() return false end,
    clicked = function(button) return button == 0 and event.x ~= nil end,
    captured = function() return event.captured end,
    position = function() return event.x or 0, event.y or 0 end,
    wheel = function() return 0 end,
}
local font = {}
function font:width(text, px) return #text*px*.54 end
function font:draw(text, x, y, px)
    labels[text] = true
    assert(x >= -1 and x+self:width(text, px) <= width+1 and y >= 0 and y+px <= height+1, text)
end
local fonts = {body = font, bold = font, serif = font}
overlay = {rect = function() end}
local function click(area) event = {x = area.cx, y = area.cy} end

-- A request needs a free cursor. Opening a phone in this frame must still pause voice activation.
local Client = require("engine.client")
local client = {
    session = {players = {{}}, id = 1, inbox = {}, host = {flush = function() end}, move = function() end},
    hud = {prompt = {}}, style = {controls = function() return 0, 0, false, false end},
    camera = {capture = function(self, active) self.active = active end},
    transmit = function(self, _, automatic) self.automatic = automatic end,
}
Client.control(client, 1/60)
assert(not client.camera.active and client.automatic)
client.hud.prompt = nil
Client.control(client, 1/60)
assert(client.camera.active and client.automatic)
client.hud.device = "phone"
Client.control(client, 1/60)
assert(not client.camera.active and not client.automatic)

local f, a, b, _, two = fixture()
local c = f:join(2, "Lea")
c.x, c.z, a.yaw = 0, 4.25, 0
f:update(6)
local session = {id = a.id, players = f:snapshot(), tick = f.sim.tick, inbox = f.inbox[a.id],
    replication = {world = f.sim.world}}
function session:action(message)
    self.sent = message
    f.sim.service:receive(a, message:sub(5))
end
local menu = Gestures.new(fonts, function(data) session:action(data) end)
local hud = Hud.new(fonts, function(data) f.sim.service:receive(b, data:sub(5)) end)
local view = {me = b, players = session.players, inbox = f.inbox[b.id]}

-- Two strangers one shoulder width apart can share a distance and an eight-way bearing.
local left, right = session.players[b.id], session.players[c.id]
local lx, lz, rx, rz = left.x, left.z, right.x, right.z
left.x, left.z, right.x, right.z = -0.34, 3.96, 0.34, 3.96
local options = require("games.linden.partners.choices")(session)
assert(#options == 2 and options[1].name == "Auf 1 Uhr" and options[2].name == "Auf 11 Uhr")
left.x, left.z, right.x, right.z = lx, lz, rx, rz

-- A closer bystander cannot replace the selection. Accept only from a focused, previously displayed prompt.
for i, action in ipairs(Catalog.gestures) do
    session.tick = f.sim.tick
    menu:open(a, session)
    if i == 1 then click(Layout.new().pair) else event = {key = string.byte("Z")} end
    menu:input()
    assert(menu.pair.people[1].id == c.id and menu.pair.people[2].id == b.id)
    event = {key = key.down}
    menu:input()
    assert(menu.pair.person == 2)
    for j = 2, i do event = {key = key.right} menu:input() end
    menu:render()
    if i == 2 then click(Menu.layout().rows[i]) else event = {key = key.enter} end
    menu:input()
    assert(not menu.active and two.current.action == action and not c.partnership)
    event = {key = key.enter}
    assert(not hud:control(view, 0) and not a.state.partner)
    Prompt.draw(hud, two)
    assert(labels["Enter   Annehmen"] and labels[Catalog.labels[action]])
    event.blur = true
    assert(hud:control(view, 0) and not a.state.partner)
    event.blur = false
    if i == 2 then
        event = {x = width/2+93, y = height-66, captured = true}
        assert(not hud:control(view, 0) and not a.state.partner)
        event.captured = false
    end
    assert(hud:control(view, 0) and a.state.partner.action == action)
    event = {key = key.escape}
    assert(hud:control(view, 0))
    f:done()
    assert(hud:control(view, 0))
    Prompt.draw(hud, two)
    assert(not hud:control(view, 0))
    f:update(180)
    width, height = 1280, 800
end

-- A bag transfer exits the wardrobe to show the action. An already open inventory is refreshed on receipt.
local editor = {finish = function(self) self.finished = true end}
local ui = Items.new(editor)
ui:sync(session)
ui:select(1)
ui:open("bag", "pocket")
ui:open("item", "water")
ui:layout()
assert(ui.rows[2].name == "Übergeben")
ui.rows[2].action()
ui:layout()
assert(ui.rows[2].name == "Rechts von dir")
ui.rows[2].action()
assert(editor.finished and session.sent:match("give pocket water %d+$"))
assert(two.current.incoming and two.current.action == "water" and not c.partnership)
Prompt.draw(hud, two)
event = {key = key.enter}
assert(hud:control(view, 0))
f:update(Catalog.contact)
ui:sync(session)
assert(ui.request == "view")
ui:sync(session)
assert(not ui.state.pocket.water)
f:update(180)
f:done()
ui.state.locker = {bread = 1}
ui:open("bag", "locker")
ui:open("item", "bread")
ui:layout()
for _, row in ipairs(ui.rows) do assert(row.name ~= "Übergeben") end
input, overlay, window.size, window.focused = before, drawing, size, focus
