-- Rent a garage and a container, watch the door move with a car behind it, and open the shelves.
local Boxes = require("games.linden.tenancy.boxes")
local Condition = require("games.linden.replication.condition")
local Containers = require("games.linden.tenancy.containers")
local Game = require("games.linden")
local Shelter = require("games.linden.ownership.shelter")
local Tuning = require("games.linden.vehicles.tuning")
local test = require("tests.device_client")
local client, me, sim, step, click = test.client, test.me, test.sim, test.step, test.button
local world, session, inbox = sim.world, client.session, client.session.inbox
local service = sim.world.exchange.tenancy
local time = 2

local function stand(x, z, yaw)
    me.x, me.z, me.yaw, me.state.floor, me.state.activity = x, z, yaw, 0, nil
    client.camera.yaw = yaw
    sim.interest:update(me)
    world.occupants:update(me)
end

-- Let some time pass and keep a picture.
local function shot(name, seconds)
    for _ = 1, 10 do
        time = time + (seconds or 0)/10
        client.actors:update(session.players, 1)
        client:render(time)
    end
    client:render(time, name and "build/" .. name .. ".png")
end

local function press(letter) step({key = string.byte(letter)}) end

local function app(capture)
    press("I")
    step()
    if client.hud.app ~= "home" then click("home") end
    click("page 2")
    click("homes", capture)
end

local function rent(unit, capture)
    app()
    click("@rent " .. unit.id, capture)
    step()
    click("@pay")
    step()
    assert(inbox.homes.keys[unit.id].mine)
    press("I")
    step()
end

me.created, me.economy.bank = true, 5000000
session.managed, session.world = true, world
me.consentDue, me.characterAge, me.characterName = nil, 30, "Frank West"
session.profile = Game.characters.parse(Game.characters.packet(me, "ready"))
client.editor:sync(session)
inbox:enter(world)

-- The garage with the most neighbours shows a moving door next to fixed ones.
local garage = Boxes.byId["stadtring/1"] or Boxes[1].units[1]
local function at(u, v, turn)
    local x, z = Boxes.point(garage, u, v)
    stand(x, z, (turn or 0) - garage.yaw)
end
at(.4, 1.6)
step()
shot("lager-garage-frei")
rent(garage, "lager-garage-app")
shot("lager-garage-offen")
local deed = world.deeds:issue("Frank:0", 1, Tuning.stock, Condition.new, garage.id)
assert(Game.action(world, me, sim.players, "use") and Game.action(world, me, sim.players, "use") and deed.car)
at(0, 5)
shot("lager-tor-auf")
at(.4, 1.6)
assert(Game.action(world, me, sim.players, "use") and not deed.car)
at(0, 5)
shot("lager-tor-25", .55)
shot("lager-tor-50", .35)
shot("lager-tor-75", .35)
shot("lager-tor-zu", 1)
at(0, 30, math.pi)
shot("lager-tor-weit")
at(.4, 1.6)
shot("lager-tor-hinweis")
assert(Game.action(world, me, sim.players, "use") and deed.car)
at(1.5, -2.9, math.pi)
shot("lager-regal-hinweis", 2)
press("E")
client.editor:sync(session)
step()
client.editor:sync(session)
step(nil, "lager-regal")
assert(client.editor.inventory.state.ground.id == "cupboard" and #client.editor.inventory.stores == 2)
client.editor:finish()
assert(Game.action(world, me, sim.players, "use") == false)
at(1.5, -1.5, math.pi)
shot("lager-tor-innen-auf")
assert(Game.action(world, me, sim.players, "use") and service.leases.units[garage.id].locked)
shot("lager-tor-innen-zu", 3)
Shelter.update(world.exchange)

-- A container of the freight yard.
local unit = Containers[1].units[1]
stand(unit.x + 1.1*unit.nx, unit.z, unit.nx > 0 and math.pi/2 or -math.pi/2)
step()
shot("lager-container-frei")
rent(unit)
shot("lager-container-hinweis")
press("E")
client.editor:sync(session)
step()
client.editor:sync(session)
step(nil, "lager-container")
assert(#client.editor.inventory.stores == 4)
-- A refused look into another shelf leaves the name of the open one alone.
local bags = client.editor.inventory
local answer, name = inbox.economy, bags.shelf.name
local function reply(status, state)
    inbox.economy = {status = status, state = state, here = answer.here, at = answer.at}
    bags:sync(session)
end
bags.wanted, bags.pending, bags.reading = "cupboard-3", clock.now(), true
reply("busy")
assert(not bags.pending and not bags.wanted and bags.shelf.name == name)
bags.pending, bags.reading = clock.now(), false
reply("moved", answer.state)
assert(bags.shelf.name == name)
client.editor:finish()
app("lager-vertraege")
click("@unit " .. garage.id, "lager-vertrag")
