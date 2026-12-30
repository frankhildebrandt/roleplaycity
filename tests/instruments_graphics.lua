local Game = require("games.linden")
local Client = require("engine.client")
local Chassis = require("games.linden.vehicles.chassis")
local Riders = require("games.linden.vehicles.riders")
local client = Client.new(Game, {name = "Frank", slot = 0, hidden = true}, require("tests.devices").new(7))
local me, inbox = Game.spawn(1, "Frank"), Game.inbox.new()
me.state.look = require("games.linden.editor.templates").codes[5]
me.created, me.characterName, me.characterAge = true, "Frank West", 29
Game.characters.join(me)
client.editor.profile = assert(Game.characters.parse(Game.characters.packet(me, "ready")))
client.session = {players = {me}, id = 1, count = 1, inbox = inbox, action = function() end}
local world, hud = client.world, client.hud
local view, service, speaking = client.style.view
client.style = setmetatable({view = function(c)
    local v = view(c)
    v.vehicleService, v.active, v.automatic = service, speaking, speaking
    return v
end}, {__index = client.style})

-- Forward every glyph to the renderer and check exactly when the speedometer is visible.
local native, visible = hud.fonts.bold
local bold = {}
function bold:width(...) return native:width(...) end
function bold:draw(text, ...)
    if text == "km/h" then visible = true end
    native:draw(text, ...)
end
hud.fonts = setmetatable({bold = bold}, {__index = hud.fonts})
window.limit(0)
assert(not window.visible() and os.ensureDirectory("build"))

-- Use the same stretch of road for every vehicle and deterministic driving snapshots.
local previous
local function drive(kind, speed, gear, rpm, energy, damage)
    if previous then
        local car = world.vehicles.list[me.state.car]
        car.x, car.y, car.z, car.yaw = unpack(previous)
        Riders.leave(car, me)
        car.speed = 0
    end
    for _, car in ipairs(world.vehicles.list) do
        if car.kind == kind then
            previous = {car.x, car.y, car.z, car.yaw}
            car.x, car.z, car.yaw = -37, 13.7, -math.pi/2
            car.y = world:height(car.x, car.z)
            car.speed, car.gear, car.rpm, car.energy, car.damage = speed, gear, rpm, energy, damage
            me.x, me.z = Chassis.point(car, car.spec.seatX, car.spec.seatZ)
            me.yaw = car.yaw
            Riders.board(car, me, 1)
            return car
        end
    end
    error("Unknown vehicle")
end

local function capture(name, hour)
    local w = window.size()
    visible = false
    world.environment = Game.environment.preview(hour or 13)
    client.actors:update({me}, 1)
    client:render(1, ("build/instruments-%d-%s.png"):format(w, name))
    local modal = hud.device or client.gestures.active or client.editor.active or inbox.paused
    assert(visible == (not modal and me.state.car ~= nil), name)
end

local function resize(width, height)
    window.resize(width, height)
    window.begin()
    window.finish()
    local w, h = window.size()
    assert(math.abs(w - width) <= 1 and math.abs(h - height) <= 1)
end

resize(1920, 1080)
drive(15, 19.5, 2, 4100, 0.62, 0.14)
capture("motorbike", 17)
for _, size in ipairs({{1280, 800}, {560, 420}}) do
    resize(unpack(size))
    drive(1, 16.4, 3, 2713, 0.73, 0.03)
    capture("day")
    client.camera.first, speaking = true, true
    capture("cockpit", 23)
    client.camera.first, speaking = false, false
    drive(4, -4.3, -1, 1330, 0.13, 0.22)
    capture("reverse", 17)
    drive(12, 6.7, 1, 73, 0, 0)
    capture("bike")
    local car = drive(3, 19.8, 1, 5218, 0.84, 0)
    capture("charged")
    car.energy = 0.04
    capture("electric", 23)
    car.gear, car.rpm, car.speed, car.energy, car.damage = 0, 0, 0, 0.006, 0.82
    service = true
    capture("reserve")
    car.energy, car.damage = 0, 1
    service = nil
    capture("breakdown")
    client:action("service")
    inbox.economy = {status = "ready", state = me.economy or require("games.linden.economy.record").new()}
    hud.counter:sync(inbox)
    assert(hud.counter.offer.action == "help")
    capture("hilfe")
    hud:dismiss()
    inbox:notify("Mira", "Neue Nachricht", "messages")
    inbox.alert.at, speaking = clock.now() - 0.6, true
    capture("preview")
    assert(hud.peekBox)
    inbox.alert, speaking, service = nil, false, nil
    inbox.warning = {text = "Du bist wieder bei Bewusstsein.", untilTime = clock.now() + 10}
    capture("notice")
    inbox.warning = nil
    car.damage, car.energy = 0, 1
    inbox.paused = clock.now() + 120
    capture("paused")
    inbox.paused = nil
    client:action("phone")
    capture("phone")
    inbox.contacts["1234"] = {name = "Mira", number = "1234", slot = 2, unread = 0, history = {
        {time = "13:00", text = "Kommst du zum Kai?"}}}
    hud:show("thread", view(client), "1234")
    capture("chat")
    client:action("map")
    capture("map")
    hud:dismiss()
    client:action("gestures")
    capture("gestures")
    client.gestures:close()
    client:action("sheet")
    assert(client.editor.sheet)
    capture("sheet")
    client.editor:finish()
    client:action("garage")
    inbox.economy = {status = "ready", state = me.economy}
    hud.preview:sync(inbox)
    capture("garage")
    hud:dismiss()
end
assert(world.vehicles:leave(me))
capture("on-foot")
print("PASS instruments | day, night, cockpit, bicycle, warnings, phone, chat, map, gestures, sheet and garage")
