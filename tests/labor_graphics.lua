local Solo = require("games.linden.labor.solo")
local Bridge = require("games.linden.packages.bridge")
local ui = Solo.new("lotse", true)
local lab = ui.packs.labor
assert(lab.program, ui.note)
local output = arg[3] or "build/labor"
assert(os.ensureDirectory(output))
local move = {x=0,z=0}
local function run(count,path)
    for i=1,count do
        ui:update(1/60,move,false)
        if i%10==0 or i==count then
            ui:render(path and i==count and (output.."/"..path..".png") or nil)
        end
    end
end
-- An explicit capture must finish streaming the scenery before taking the shot.
local update, warmup = ui.scene.update
function ui.scene:update(player, actors, time, ready, defer)
    warmup = ready
    return update(self, player, actors, time, ready, defer)
end
run(2,"geschlossen")
ui.scene.update = nil
assert(warmup, "Lab screenshot did not request the complete scene")
if arg[4] then
    local path = arg[4]
    assert(path:match("/test%-werkstatt/%.roleplaycity/linden/werkstatt$") and os.ensureDirectory(path))
    Bridge.enable(ui.packs, path)
    assert(require("engine.publish")(path .. "/ready", "ok"))
    local deadline = clock.now()+70
    repeat
        ui:update(1/60,move,false)
        ui:render()
        assert(clock.now()<deadline,"MCP timeout")
    until overlay.file(path .. "/done")
    lab:reset()
    return
end
require("tests.labor_panels")(ui, run)

-- A failed map import must restore both the active scene and the require cache.
local layout = require("games.linden.layout")
local previous = ui.scene
local sceneClass = require("engine.client.scene")
-- Refuse incompatible light buffers before rebuilding the renderer or clearing the map cache.
local open = io.open
io.open = function(path, ...)
    if path == "shaders/lamp_block.glsl" then return open("shaders/frame.glsl", ...) end
    return open(path, ...)
end
local loaded, reason = ui.packs.reloadMap()
io.open = open
assert(not loaded and reason:find("neu starten") and ui.scene == previous)
local places = require("games.linden.economy.places")
package.preload["games.linden.layout"] = function() error("broken layout") end
local ok, err = ui.packs.reloadMap()
package.preload["games.linden.layout"] = nil
assert(not ok and err:find("broken layout") and ui.scene == previous)
assert(require("engine.client.scene") == sceneClass)
assert(require("games.linden.layout") == layout and ui.packs.reloadMap())
assert(ui.scene ~= previous and lab.frame.world == ui.world)
assert(require("engine.client.scene") ~= sceneClass and ui.scene.interior)
local counters = require("games.linden.economy.places")
assert(counters ~= places and counters.klintrook and counters.klintmorrow)
require("tests.klint_stores")
move.z=-1
run(172)
assert(ui.me.z > -2403.6 and ui.me.z < -2403.45, "unexpected stop at " .. ui.me.z)
move.z=0
assert(lab:step(ui.world,ui.me,0,"use"))
run(27)
local h = lab.program.state.height
assert(h > 0 and h < 1)
ui:reload(false)
assert(lab.program.state.height==h and lab.program.state.open)
run(65,"offen")
move.z=-1
run(72)
assert(ui.me.z < -2405, "cannot walk through open lane at " .. ui.me.z)
move.z=0
ui:reload(true)
run(3)
assert(lab:model("assets/objects/baudi_hof_poller","baudi_hof_poller",ui.world,ui.me))
run(2,"modell")
local asset = lab.models.baudi_hof_poller
assert(not lab:model("assets/objects/fehlt","baudi_hof_poller",ui.world,ui.me))
assert(lab.models.baudi_hof_poller==asset)
assert(lab:step(ui.world,ui.me,0,"storm","on"))
run(2,"regen")
if os.getenv("RPC_PHOTO_DIRECTORY") then
    local photo = ui.photos
    photo:update(ui)
    photo:act(ui, "finder")
    photo:act(ui, 1)
    photo:act(ui, "shutter")
    local deadline = clock.now()+35
    repeat
        run(1)
        photo:update(ui)
        assert(clock.now()<deadline, "Solo photo timeout")
    until not photo.shot and not photo.pending
    assert(photo.last and photo.last.w == 1920 and photo.mode == "review", photo.toast)
    run(1,"privat")
    assert(photo.reviewed and not photo:shareable(ui.session))
    photo:close(ui)
    print("PASS private solo photo", photo.last.path)
end
lab:reset()
run(1)
assert(not ui.world.labor and not ui.scene.objects.labor)
print("PASS Lua-Labor · Spielprobe, Durchfahrt, GLB, Wetter, Rücknahme")


-- Exercise the isolated admin panel without a server or a real account.
ui.id="ironhook"
assert(ui.packs.reloadMap())
assert(ui.admin and ui.me.teamRoles.team and ui.me.teamRoles.leadership)
ui.me.x,ui.me.z=84,13094
ui.admin:send("admin flight noclip")
assert(ui.me.flight and ui.me.flight.mode=="noclip")
ui.admin:send("admin flight off")
assert(not ui.me.flight and ui.me.x==84 and ui.me.z==13094)
ui.admin:send("admin debug 1")
run(2,"admin-debug")
ui.admin.menu=require("games.linden.admin.menu").new(ui.admin,ui.admin:view())
run(2,"admin")
ui.admin.menu=nil
assert(ui.packs.reloadMap() and ui.admin and ui.me.teamRoles.team)
print("PASS Ironhook local admin, flight, diagnostics, menu and reload")
require("tests.labor_panels")(ui, run)

require("tests.labor_wardrobe")(ui, run)

-- Exercise the ordinary cart and the in-process cashier in the same scene.
ui.me.x,ui.me.z = 91.4,13096.5
local menu = require("games.linden.labor.inventory").new(ui)
ui.admin.menu = menu
local shop = require("games.linden.economy.ui.shop")
local inventory = menu.inventory
assert(inventory.here == "smokeduty")
local cash = inventory.state.cash
shop.press(inventory, inventory:layout().stock[6])
run(2,"vending")
shop.press(inventory, inventory:layout().review)
shop.press(inventory, inventory:layout().cash)
inventory:sync(menu)
assert(ui.me.economy.cash == cash - 800 and require("tests.luggage").count(inventory.state.pocket, "smokespindle") == 1)
inventory:select(1)
run(2,"purchase")
ui.admin.menu = nil
print("PASS Ironhook local sales and inventory")

-- Use the same boarding point and route action as the multiplayer client.
local routes = require("games.linden.klint.transit.routes")
ui.me.x,ui.me.z = 94,13047.7
run(2)
ui.admin:bus(assert(routes.near(ui.me)))
run(2,"transit")
local bus = ui.admin.menu
local destination = bus.options[bus.row]
bus:ride()
assert(not ui.admin.menu and routes.near(ui.me).id == destination)
print("PASS Ironhook local bus ride")

-- Tab must work after hot reload, even while the local tester is inside arrivals.
ui.me.x,ui.me.z = 85.65,13093.91
run(12)
local pressed,focused = input.pressed,window.focused
local function press(code)
    window.focused = function() return true end
    input.pressed = function(k) return k==code end
    assert(ui.admin:control())
    input.pressed,window.focused = pressed,focused
end
press(string.byte("M"))
assert(ui.admin.menu.map.active)
press(string.byte("M"))
assert(not ui.admin.menu)
press(string.byte("M"))
press(key.down)
local map = ui.admin.menu.map
local target = map:target()
assert(target.id=="klintcentral")
run(2,"klint-map")
press(key.enter)
assert(not ui.admin.menu and (ui.me.x-target.x)^2+(ui.me.z-target.z)^2<16)
run(2,"klint-arrival")
print("PASS Ironhook local Tab and fast travel")

-- Exercise the ordinary cashier in the hot-reloaded lab, from the airport to a remote return.
local locations = require("games.linden.klint.rental.locations")
ui.me.x,ui.me.z,ui.me.yaw = 131.235,13036.683,math.pi
ui.camera.yaw,ui.camera.pitch = -math.pi,0.12
run(15,"conway-local")
local bank = ui.me.economy.bank
press(string.byte("E"))
press(key.right)
press(key.left)
run(2,"conway-offer")
press(key.enter)
local rental = assert(ui.me.rental,ui.admin.menu.note)
assert(ui.me.economy.bank==bank-12500 and ui.session.inbox.rental==rental.id)
run(2,"conway-pickup")
press(key.enter)
assert(not ui.admin.menu)
ui.me.x,ui.me.z = rental.x-1.49,rental.z
run(12,"conway-car")
assert(ui.sim:action(ui.me,"ride"))
rental.speed = 3
assert(not ui.packs.reloadMap() and ui.me.rental==rental)
rental.speed = 0
ui.me.economy.lease.meters = 430.5
assert(ui.packs.reloadMap())
assert(ui.me.rental~=rental and ui.me.rental.x==rental.x and ui.me.rental.z==rental.z)
rental = ui.me.rental
assert(ui.me.economy.bank==bank-12500 and ui.me.economy.lease.meters==430.5)
assert(ui.me.state.car==rental.id and rental.driver==ui.me.id and ui.session.inbox.rental==rental.id)
local pump = require("games.linden.island.stations").ironhook
rental.x,rental.z,rental.yaw,rental.energy = pump.x,pump.z,pump.yaw,0.6
rental.y = ui.world:height(pump.x,pump.z)
ui.camera.yaw = -pump.yaw
run(12)
press(string.byte("E"))
press(0)
run(2,"conway-card")
assert(ui.admin.menu.offer.card and ui.admin.menu.offer.price==0)
press(key.enter)
assert(rental.energy==1 and ui.me.economy.bank==bank-12500)
press(key.enter)
assert(not ui.admin.menu and ui.sim:action(ui.me,"ride"))
local s = locations.stations[1]
rental.x,rental.z,rental.yaw,rental.y = s.x,s.z,s.yaw,ui.world:height(s.x,s.z)
ui.me.economy.lease.meters = 12840
ui.me.x,ui.me.z,ui.me.yaw = s.terminalX+1.3,s.terminalZ,math.pi/2
ui.camera.yaw,ui.camera.pitch = -math.pi/2,0.17
run(12)
press(string.byte("E"))
run(2,"conway-bill")
press(key.enter)
assert(not ui.me.rental and not ui.session.inbox.rental and ui.me.economy.bank==bank-2885)
run(2,"conway-returned")
press(key.enter)
assert(not ui.admin.menu)
print("PASS Conway local rental and Mist Wharf refund")

-- A model edit on the roof must preserve both the seated pose and the route back out.
local roof = require("games.linden.klint.breakers.flint.site")
ui.me.x,ui.me.z = roof.point(6.39,1.31)
ui.me.state.floor = 2
run(3)
local x,z = ui.me.x,ui.me.z
assert(ui.sim:action(ui.me,"use") and ui.me.seatObject.shape.id=="eigenheim_terrassensessel")
local seated = ui.me
seated.standing.x = seated.x
seated.standing.z = seated.z
assert(not ui.packs.reloadMap() and ui.me==seated)
seated.standing.x,seated.standing.z = x,z
assert(ui.packs.reloadMap())
assert(ui.me.state.floor==2 and ui.me.state.sitting and ui.me.seatObject~=seated.seatObject)
assert(ui.me.x==seated.x and ui.me.z==seated.z and ui.me.yaw==seated.yaw)
ui.camera.yaw,ui.camera.pitch = 0.62,0.31
run(15,"terrace-seat")
ui.camera.yaw,ui.camera.pitch = -2.34,0.42
run(2,"terrace-front")
assert(ui.sim:action(ui.me,"use") and not ui.me.state.sitting and ui.me.x==x and ui.me.z==z)
assert(ui.packs.reloadMap() and ui.me.state.floor==2 and ui.me.x==x and ui.me.z==z)
print("PASS Crown Walk rooftop reload, seated pose and exit")
