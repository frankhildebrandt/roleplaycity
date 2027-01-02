local Game = require("games.linden")
local Needs = require("games.linden.economy.needs")
local Protocol = require("engine.protocol")
local Scene = require("tests.gamemaster.scene")
local Signal = require("tests.signal")
local Spot = require("games.linden.tenancy.spot")
local Stock = require("games.linden.klint.homes.stock")
local Storeys = require("games.linden.klint.homes.storeys")
-- A hidden game master sees and hears a place without leaving a trace there.
local s = Scene.new()
local sim, world = s.sim, s.sim.world
s.f.sent = {}
for id = 1, 4 do s:player(id).created = true end
local me, other = s:player(1), s:player(2)
s:grant(3, {gamemaster = true})
s.server.host = {send = function() end}

local function seen(by) return assert(Protocol.readSnapshot(Protocol.snapshot(sim, by), Game)).players end

-- Stand at a distance in front of a door, looking and walking through it if `ticks` are given.
local function stand(id, door, distance)
    s:player(id).state.floor = door.floor or 0
    s:put(id, door.x + distance * door.sin, door.z + distance * door.cos)
end
local function side(player, door) return (player.x - door.x) * door.sin + (player.z - door.z) * door.cos end
local function walk(door, ticks)
    for _ = 1, ticks do
        sim:input(s:player(1), {x = -door.sin, z = -door.cos})
        sim:step()
    end
end

local manual, automatic = world.grid:at(0, 0).shops[2].door, nil
for _, door in pairs(world.objects.entrances) do
    if type(door) == "table" and door.automatic and door.style == "clinic" then automatic = door end
end

-- Nobody else gets there: without the right, on duty, hurt or with full hands.
assert(s:ask(2, "direct run hide") == nil and not other.hidden)
local start = {x = me.x, z = me.z}
me.state.duty = 1
s:direct("run hide", "duty")
me.state.duty, me.economy.rest = nil, 5
s:direct("run hide", "hurt")
me.economy.rest, me.state.carry = 0, 1
s:direct("run hide", "busy")
me.state.carry = nil
assert(seen(other)[1] and seen(me)[2] and not me.hidden)
s:direct("stop hide", "gone")

s:direct("run hide", "started")
assert(me.hidden and sim.players[1] == me and not sim.present[1] and sim.count == 4)
assert(not seen(other)[1] and not seen(s:player(3))[1], "Not even another game master sees the figure")
assert(seen(me)[1] and seen(me)[2], "The own figure and everybody else stay in sight")
assert(s:inbox(1).direction.running[1].key == "hide")
local entry = s:inbox(3).direction.running[1]
assert(entry.by == me.characterName and entry.key ~= "hide", "Other game masters know about it but cannot end it")
assert(s:ask(3, "direct stop hide") == "gone" and me.hidden)
assert(s.tools.journal.list[#s.tools.journal.list].deed:find("^Unsichtbar"))
s:direct("run hide", "busy")

-- Voices reach the hidden figure but never leave it.
local packet = opus.Encoder.new():encode(Signal.frame(12))
s:put(1, other.x, other.z + 1)
local function heard(speaker)
    local list = {}
    speaker.voiceBudget = 6
    sim:voice(speaker, packet, function(id) list[id] = true end)
    return list
end
assert(not next(heard(me)) and heard(other)[1])

-- Walk through a closed and through a locked door, which both stay as they are. An automatic one does not notice.
for _, door in ipairs({manual, automatic}) do
    for _, locked in ipairs({false, true}) do
        world.open[door.lockId or -1] = locked or nil
        stand(1, door, 1.4)
        walk(door, 90)
        assert(side(me, door) < -0.5, "The door is in the way")
        assert(not world.open[door.id] and not (door.angle and door.angle ~= 0))
        world.open[door.lockId or -1] = nil
    end
end
stand(2, automatic, 1.4)
for _ = 1, 90 do sim:input(other, {x = -automatic.sin, z = -automatic.cos}) sim:step() end
assert(world.open[automatic.id] or side(other, automatic) < 0, "The same door opens for everybody else")

-- So does the entrance of a rented flat, which opens to nobody without a key.
Stock.all()
local unit = Stock.units["slate-mason-2/3b"]
world.leases:sign("Ida:0", unit, math.floor(clock.unix()))
world.leases:lock(world.leases:of("Ida:0", unit.id), true)
for _, door in ipairs(Storeys.get(world.objects, unit.building, unit.level).doors) do
    if door.unit == unit and door.closer then
        local outside = door.swing > 0 and -1 or 1
        stand(1, door, 1 * outside)
        for _ = 1, 90 do
            sim:input(me, {x = -door.sin * outside, z = -door.cos * outside})
            sim:step()
        end
        assert(Spot.inside(me) == unit and not world.open[door.id], "The flat stays shut")
    end
end
me.state.floor = 0

-- Walls hold, and somebody else may stand or walk in the same spot.
stand(1, manual, 1.4)
me.x = me.x + 2.2 * manual.cos
me.z = me.z - 2.2 * manual.sin
walk(manual, 120)
assert(side(me, manual) > 0, "A wall let somebody through")
s:put(2, -104, 80)
s:put(1, -104, 80.3)
assert(not world.occupants:blocked(other, me.x, me.z) and not world.occupants:blocked(me, other.x, other.z))

-- Hands, phone and weapons rest. Only what changes the place works.
for _, action in ipairs({"use", "wave", "sit", "pick", "emote:1"}) do
    sim.tick = sim.tick + 20
    assert(not sim:action(me, action), action)
end
s:ask(1, "text " .. other.number .. " Hallo")
assert(#s:heard(1, ".") == 0 and #s:heard(2, ".") == 0)
s:ask(2, "offer 1")
assert(#s:heard(1, ".") == 0, "Nobody can offer anything to somebody hidden")
s:ask(1, "direct run weather rain 0 5")
assert(s.tools.sky.active.weather, "The other tools keep working")
s:direct("stop weather", "ended")
assert(Game.roams(me, "travel:1") and not Game.roams(me, "use") and not Game.roams(other, "travel:1"))

-- The figure appears again where it began, and the log knows both moments.
local function back(what)
    s:wait(1)
    me = s:player(1)
    assert(not me.hidden and sim.present[1] == me and not me.flight, what)
    assert(math.abs(me.x - start.x) < 1 and math.abs(me.z - start.z) < 1, what)
    local list = s.tools.journal.list
    assert(list[#list].deed == "Beendet: Unsichtbar" or list[#list - 1].deed == "Beendet: Unsichtbar", what)
    assert(#s:inbox(3).direction.running == 0, what)
end
s:direct("stop hide", "ended")
back("stop")
s:put(2, -104, 80)
assert(seen(other)[1] and world.occupants:blocked(other, me.x, me.z))

-- So it does after a lost right, a lost connection, a faint and a stopped server.
local function hide()
    s:direct("run hide", "started")
    s:put(1, -60, 200)
end
hide()
s:grant(1, {})
back("right")
s:grant(1, {gamemaster = true})
hide()
s:rejoin(1)
me = s:player(1)
me.created = true
back("connection")
hide()
sim:flush()
assert(s.f.store:read("Test"))
local stored = Game.spawn(9, "Test")
assert(Game.profile.restore(world, stored, {}, s.f.store:read("Test"), Game.radius))
assert(math.abs(stored.x - start.x) < 1 and math.abs(stored.z - start.z) < 1, "A crash leaves the place of the start")
s:direct("stop hide", "ended")
hide()
me.economy.hunger = Needs.hunger - 1
s.f:advance(1)
assert(me.economy.rest > 0, "Hunger goes on")
back("faint")
me.economy.rest, me.economy.hunger, me.faint, me.state.ragdoll = 0, 0, nil, nil

-- A guest role hides as well and ends in one piece.
s:direct("run role 30 " .. other.state.look .. " Jonte Ahlers", "started")
hide()
s:direct("stop role", "ended")
back("role")
assert(not next(sim.unseen) and not heard(s:player(1))[1], "The guest still listens")

-- Hiding ends a ring at a door like walking away, so nobody can open it for somebody who seems to have left.
local bell, lease = sim.service.tenancy.bell, world.leases:of("Ida:0", unit.id)
local entrance
for _, door in ipairs(Storeys.get(world.objects, unit.building, unit.level).doors) do
    if door.unit == unit and door.closer then entrance = door end
end
me = s:player(1)
stand(1, entrance, entrance.swing > 0 and -1 or 1)
bell:ring(me, lease, entrance)
local ticket = assert(me.ring).ticket
s:direct("run hide", "started")
assert(bell:admit(s:player(3), ticket) == "gone" and not world.open[entrance.id] and not lease.guests[me])
bell:update()
assert(not me.ring and not bell.rings[ticket])
