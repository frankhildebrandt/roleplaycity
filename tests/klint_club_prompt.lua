if not ... then package.path = "./?.lua;./?/init.lua;" .. package.path end

local events = require("tests.klint_club_input").new()
local labels
local function noop() end
local function no() return false end
local font = {}
function font:width(text, px) return #text * px * .52 end
function font:draw(text, left, top, size)
    if text:lower():find("bestellen") then
        local w, h = window.size()
        assert(size >= 13 and left >= 48 and left + self:width(text, size) <= w - 47 and top > h - 68)
    end
    labels[#labels+1] = text
end

local Client = require("engine.client")
local Protocol = require("engine.protocol")
local Game = require("games.linden")
local Style = require("games.linden.client")
local Places = require("games.linden.economy.places")
local Shop = require("games.linden.economy.ui.shop")
local f = require("tests.economy.fixture").new()
local p, inbox = f:join(1, "Nora")
local world = f.sim.world
local config = {name = "Nora", hidden = true}
local fonts = {body = font, bold = font, serif = font}
local editor = Style.editor.new(config, fonts)
local session = {game = Game, id = 1, managed = true, inbox = inbox, host = {flush = noop}, move = noop}
session.profile = Game.characters.parse(Game.characters.packet(p, "ready"))
function session:action(data)
    if data == "use" then return assert(f.sim:action(p, data)) end
    if data == "app econ view" then return f:action(p, "view", "ready") end
    assert(data == "app device 1" or data == "app device 0", data)
end
local client = setmetatable({
    style = Style, game = Game, editor = editor, session = session, world = world,
    camera = {yaw = 0, capture = noop, orbit = noop},
    voice = {capture = noop, transmitting = no, playing = no, level = noop},
}, Client)
client.dispatch = function(action) client:action(action) end
local hud = Style.hud.new(fonts, client.dispatch, config)
client.hud = hud

local keyboard = "I, dann B   ·   Vor Ort bestellen"
local gamepad = "Bestellen   ·   Kreuz links, linker Stick nach oben links, A"
local function frame(expected)
    labels = {}
    local sent = #f.sent
    hud:present(Style.view(client), 0)
    local text = table.concat(labels, "|")
    assert(#f.sent == sent)
    if expected then assert(text == expected, text) else assert(not text:lower():find("bestellen"), text) end
    return text
end

local function snapshot()
    f.sim.interest:update(p)
    session.players = Protocol.readSnapshot(Protocol.snapshot(f.sim, p), Game).players
    editor:sync(session)
    return session.players[1]
end

-- Each route should open the shop directly, with no second hint in either menu.
local function open(id, usePad)
    events.controller = usePad
    frame(usePad and gamepad or keyboard)
    Style.handheld(client, 1/60)
    events:press(client, usePad and assert(events.keys.dpleft) or string.byte("I"))
    assert(editor.sheet and not editor.inventory)
    frame()
    if usePad then events:pockets(client) else events:press(client, string.byte("B")) end
    local ui = assert(editor.inventory)
    assert(ui.here == id and ui.tabs[ui.tab] == "Vor Ort" and Shop.active(ui))
    frame()
    editor:finish()
end

for _, site in ipairs(require("games.linden.klint.clubs.sites")) do
    local till, count = Places[site.id], 0
    local dx, dz = 1, 0
    if site.id == "velvetfinch" then dx, dz = 0, 1 end
    local function stand(x, z)
        p.x, p.z = x, z
        return snapshot()
    end
    for _, seat in ipairs(world.grid:at(till.x, till.z).seats) do
        local near = (seat.x-till.x)^2 + (seat.z-till.z)^2 < 2.4^2
        if near and seat.object and seat.object.shape.id == "kneipe_barhocker" then
            stand(seat.x + dx, seat.z + dz)
            local action, chair = Game.interaction(world, p, f.sim.players)
            assert(action == "sit" and chair == seat)
            open(site.id, false)
            open(site.id, true)
            events:press(client, string.byte("E"))
            assert(snapshot().state.sitting)
            open(site.id, false)
            open(site.id, true)
            events:press(client, string.byte("E"))
            assert(not snapshot().state.sitting)
            count = count + 1
        end
    end
    assert(count == (site.id == "aftercut" and 4 or 3))
    events.controller = false
    for _, d in ipairs({-1.3, 2.41}) do
        stand(till.x+dx*d, till.z+dz*d)
        frame()
    end
    stand(site.x, site.z)
    frame()
    local me = stand(till.x+dx*2.39, till.z+dz*2.39)
    frame(keyboard)
    local walls = world.grid:at(me.x, me.z).solids
    walls[#walls+1] = {x = (me.x+till.x)/2, z = (me.z+till.z)/2, w = .2, d = .2, h = 3}
    frame()
    walls[#walls] = nil
    me.state.floor = 1
    frame()
    me.state.floor = 0
    client:action("phone")
    frame()
    assert(hud.device == "phone")
    hud:dismiss()
    frame(keyboard)
    events.w, events.h = 1280, 800
end

-- Higher-priority actions and notices take the space until they clear.
local me = session.players[1]
for _, field in ipairs({"activity", "carry", "device", "aim"}) do
    me.state[field] = true
    frame()
    me.state[field] = nil
end
events.blur = true
frame()
events.blur = false
me.boarding = true
frame()
me.boarding = nil
local fleet = world.vehicles
local taxi = {id = 32, x = me.x, z = me.z, spec = {name = "Taxi"}}
world.vehicles = {list = {[taxi.id] = taxi}, nearest = function() return taxi, 1 end}
assert(frame():find("Einsteigen"))
inbox.rental = taxi.id
assert(frame():find("Einsteigen"))
inbox.rental = nil
world.vehicles = fleet
hud.counter = {draw = noop}
frame()
hud.counter = nil
for field, value in pairs({warning = {}, paused = 1, call = {}, shortcut = {index = 1, at = clock.now()},
    alert = {title = "Telefon", detail = "Nachricht", app = "messages", at = clock.now()}}) do
    inbox[field] = value
    frame()
    inbox[field] = nil
    frame(keyboard)
end
editor.economy = false
frame()
editor.economy = true

-- Ordinary tills get no club hint. The airport vending machine keeps its own.
for _, id in ipairs({"kneipe", "klintmorrow"}) do
    f:visit(p, id)
    snapshot()
    frame()
end
p.x, p.z = Places.smokehall.x, Places.smokehall.z - 1
snapshot()
assert(frame():find("Zigarettenautomat"))
events:close()
print("Klint club prompts: 10 stools, keyboard and controller, register visibility and HUD priority")
