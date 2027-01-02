-- Rent the flat behind a door, look at every page of the app, ring as a visitor and open the cupboard.
local Game = require("games.linden")
local Access = require("games.linden.klint.homes.access")
local Cupboard = require("games.linden.tenancy.cupboard")
local Roster = require("games.linden.jobs.roster")
local Stock = require("games.linden.klint.homes.stock")
local Storeys = require("games.linden.klint.homes.storeys")
local rent = require("games.linden.tenancy.rent").quote
local test = require("tests.device_client")
local client, me, guest, sim = test.client, test.me, test.guest, test.sim
local hud, inbox, step, click = client.hud, client.session.inbox, test.step, test.button
local world = sim.world
local service = sim.world.exchange.tenancy

local function stand(player, x, z, floor)
    player.x, player.z, player.state.floor, player.state.activity = x, z, floor or 0, nil
    sim.interest:update(player)
    world.occupants:update(player)
end

local function press(letter, capture) step({key = type(letter) == "string" and string.byte(letter) or letter}, capture) end

-- Take the phone out and open the app. A fresh notice would open its own page first.
local function app(capture)
    press("I")
    step()
    if hud.app ~= "home" then click("home") end
    click("page 2")
    click("homes", capture)
end

Stock.all()
local unit = assert(Stock.units["slate-mason-6/2a"])
local door
for _, other in ipairs(Storeys.get(world.objects, unit.building, unit.level).doors) do
    if other.unit == unit and other.closer then door = other end
end
local side = door.swing > 0 and -1 or 1
local function outside(player, distance, along)
    stand(player, door.x + side*distance*door.sin + (along or 0)*door.cos,
        door.z + side*distance*door.cos - (along or 0)*door.sin, door.floor)
    player.yaw = math.atan2(side*door.sin, side*door.cos)
    if player == me then client.camera.yaw = player.yaw end
end

me.created, guest.created, me.economy.bank = true, true, 5000000
local session = client.session
session.managed, session.world = true, world
me.consentDue, me.characterAge, me.characterName = nil, 30, "Frank West"
session.profile = Game.characters.parse(Game.characters.packet(me, "ready"))
client.editor:sync(session)
press("I")
click("page 2", "wohnen-raster")
click("homes", "wohnen-leer")
click("@tab 2", "wohnen-frei")
click("@tab 3", "wohnen-lager")
click("@tab 1")
press(key.escape)
outside(me, 1.1)
step()
step(nil, "wohnen-tuer-frei")
app("wohnen-vor-ort")
click("@rent " .. unit.id)
step(nil, "wohnen-pruefen")
click("@pay")
step(nil, "wohnen-gemietet")
click("@unit " .. unit.id, "wohnen-vertrag")
assert(inbox.homes.keys[unit.id].mine and me.economy.bank == 5000000 - rent(unit))
click("@lend", "wohnen-niemand")
click("back")
outside(guest, 1, .7)
test.remote("offer 1")
client.session:action("app agree " .. guest.number)
click("home")
click("page 2")
click("homes")
click("@unit " .. unit.id)
click("@lend", "wohnen-geben")
click("@to " .. guest.number)
step(nil, "wohnen-schluessel")
assert(#inbox.homes.keys[unit.id].holders == 1 and test.peer.homes.keys[unit.id])
click("@recall " .. guest.number)
click("@recall " .. guest.number)
step()
assert(#inbox.homes.keys[unit.id].holders == 0)
click("@quit", "wohnen-ausziehen")
click("@map " .. unit.id)
step(nil, "wohnen-karte")
assert(hud.app == "map" and hud.map.pin.name == unit.building.address)
press(key.escape)
step(nil, "wohnen-tuer-eigen")

-- The bell shows with the phone away and as a page of its own.
outside(me, 3)
sim.tick = sim.tick + 900
Access.knock(world, guest, door)
step(nil, "wohnen-klingel-hinweis")
app("wohnen-klingel")
click("@admit " .. inbox.homes.rings[1].ticket)
step(nil, "wohnen-eingelassen")
assert(world.open[door.id] and test.peer.alert.title == "Die Tür ist offen")
press(key.escape)
world.open[door.id] = nil

-- E opens the cupboard, also next to the other things.
local spot
for _, item in ipairs(Storeys.get(world.objects, unit.building, unit.level).items) do
    if item.unit == unit then
        local b = item.shape.bounds
        local u, v = b.x, b.z + b.d/2 + .5
        local x, z = item.x + item.c*u + item.s*v, item.z - item.s*u + item.c*v
        local _, place = Cupboard.near(world, {x = x, z = z, state = {floor = unit.level}})
        if place then spot = {x = x, z = z, yaw = item.yaw, place = place} break end
    end
end
stand(me, spot.x, spot.z, unit.level)
me.yaw, client.camera.yaw = spot.yaw, spot.yaw
step()
step(nil, "wohnen-schrank-hinweis")
press("E")
client.editor:sync(session)
step()
client.editor:sync(session)
step(nil, "wohnen-schrank")
assert(client.editor.inventory and client.editor.inventory.state.ground.id == "cupboard")
client.editor:finish()
assert(not client.editor.active)

-- A stranger reads what the door says, and after the end the app shows the way to the City Hall.
local lease = world.leases:of(Roster.figure(me), unit.id)
local entry = service.cupboards:of(me.name, unit.id, spot.place)
entry.bag.slots[1] = {id = "salve", count = 1}
lease.ends = clock.unix() + 60
step()
app("wohnen-kurz")
press(key.escape)
lease.ends = clock.unix() - 1
service:update()
app("wohnen-abgelaufen")
click("@counter")
step(nil, "wohnen-weg")
press(key.escape)
world.leases:sign("Mira:0", unit, clock.unix())
inbox.homes.city[unit.id] = "locked"
outside(me, 1.1)
step()
step(nil, "wohnen-klingeln")
stand(me, Cupboard.counter.x, Cupboard.counter.z + 1.5)
me.yaw, client.camera.yaw = 0, 0
step()
step(nil, "wohnen-rathaus")
press("E")
client.editor:sync(session)
step()
client.editor:sync(session)
step(nil, "wohnen-abholen")
assert(client.editor.inventory.state.ground.slots[1].id == "salve")

-- The tablet and a small window hold everything as well.
client.editor:finish()
assert(not client.editor.active)
window.resize(560, 420)
press("T")
step(nil, "wohnen-tablet-klein")
