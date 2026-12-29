local Game = require("games.linden")
local World = require("engine.world")
local Scene = require("engine.client.scene")
local Style = setmetatable({fov = 58}, {__index = require("games.linden.client")})
local Homes = require("games.linden.housing.homes")
local Fixture = require("tests.housing.fixture")
local Apps = require("games.linden.devices.apps")
local Hud = require("games.linden.hud")
local inbox = require("games.linden.social.inbox").new()
local output = arg[3] or "build/housing"
assert(os.ensureDirectory(output))
window.open(1280, 720, "Wohnen", true)
window.limit(0)
local world, f, flat = World.new(Game.layout), Fixture.new(), Homes[1]
Game.prepare(world)
world.environment = Game.environment.preview(14)
local fonts = require("engine.client.fonts").new()
local scene = Scene.new(world, Style, fonts)
local origin = flat.site.origin
local base = world:height(origin.x, origin.z)

-- A separate client world receives the actual housing payloads, with no network or audio devices.
if not Apps.screens.housing then
    Apps.screens.housing = require("games.linden.housing.app")
    Apps.tablet[#Apps.tablet+1] = "housing"
end
inbox.housing = require("games.linden.housing.inbox").new()
function f.receive(id, payload) if id == 1 then inbox.housing:receive(payload) end end
local me, visitor = f:join(1, "Nora"), f:join(2, "Emil")
local view = {me = me, inbox = inbox, location = flat.site.address, world = world}
local hud = Hud.new(fonts, function(data)
    if data:match("^app device ") then return end
    f.sim.tick = f.sim.tick+30
    f.service:receive(me, assert(data:match("^app housing (.+)$"), data))
end)
hud.notifications = true
local time = 0

local function frame(name, tx, ty, tz)
    inbox.housing:sync(world, inbox, hud.app)
    assert(not window.visible() and not world:blocked(me.x, me.z, Game.radius))
    local x, z = Homes.point(flat.site, tx or -.55, tz or -4.75)
    local eye, aim = {x = me.x, y = base+1.64, z = me.z}, {x = x, y = base+(ty or 1.49), z = z}
    local camera = {eye = eye, target = aim, yaw = math.atan2(x-me.x, me.z-z)}
    time = time+1
    scene:update(me, {}, time, true)
    scene:render(me, {}, camera, time)
    hud:present(view, time)
    if name then assert(window.screenshot(output .. "/" .. name .. ".png")) end
    window.finish()
end

-- Hit the exact rendered button through the device transform and the ordinary @ dispatch path.
local function click(action, capture)
    local ui = hud.frame
    for _, box in ipairs(ui.areas) do
        if box.id == action then
            input.position = function()
                return ui.x+(box.x+box.w/2)*ui.scale, ui.y+(box.y+box.h/2)*ui.scale
            end
            assert(ui:hit() == action, action)
            hud:press(action, view)
            return frame(capture)
        end
    end
    error("Missing " .. action)
end

f:at(me, 0, -.87)
f:at(visitor, -1.33, -3.08)
Fixture.connect(me, visitor)
inbox:receive("contact " .. visitor.number .. " 2 " .. visitor.characterName)
inbox.alert = nil
hud:launch("tablet", view)
frame()
for i, id in ipairs(Apps.tablet) do
    if id == "housing" and i > 6 then click("page " .. math.ceil(i/6), "start") end
end
click("housing", "wohnungen")
click("@ask rent", "abschluss")
click("@confirm", "vertrag")
assert(inbox.housing.homes.backbord.role == "owner")
click("close")
f:send(visitor, flat, "ring", "rang")
frame()
assert(not hud.device and hud.alert.app == "housing")
hud:launch("phone", view)
assert(hud.app == "housing" and hud.device == "tablet")
frame("klingel")
click("@admit 1")
assert(f.service.bell:admitted(visitor, flat))
click("@tab keys")
click("@tab give", "kontakte")
click("@ask grant " .. visitor.number)
click("@confirm")
click("@tab keys", "schluessel")
f:at(me, -3.11, -3.09)
click("@tab furnish")
for i, piece in ipairs({"plant", "chair", "music"}) do
    click("@slot " .. i)
    click("@pick " .. piece)
end
assert(#world.dynamic.moved == 4 and #f.world.dynamic.moved == 4)
frame("einrichten", -7.46, 1.07, -2.37)
window.resize(560, 420)
frame("klein")
click("@slot 2")
window.resize(1280, 720)
click("close")
frame("wohnen", -7.46, 1.07, -2.37)
frame("kueche", -2.66, .90, -1.68)
f:at(me, -6.512, -5.296)
frame("schlafen", -8.97, .87, -5.31)
for _, item in ipairs(world.dynamic.moved) do assert(scene.objects.cache[item.shape].model) end
print("PASS housing graphics, hidden tablet, bell entry, key management and furnished rooms")
