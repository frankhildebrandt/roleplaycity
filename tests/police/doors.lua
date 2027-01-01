-- Breaking doors open, closing them behind the burglar, the locksmith in the backyard and the alarm of a monitor.
local Kit = require("tests.luggage")
local Scene = require("tests.police.scene")
local Locks = require("games.linden.jobs.locks")
local Breach = require("games.linden.doors.breach")
local Locksmith = require("games.linden.police.locksmith")
local Motion = require("games.linden.doors.motion")
local Wire = require("games.linden.records.wire")
local s = Scene.new()
local sim, f, chief, officer, ben, ida, doctor = s.sim, s.f, s.chief, s.officer, s.ben, s.ida, s.doctor
local world, police = sim.world, s.police
local open, locks = world.open, world.locks

-- A door of a house with enough room on both sides, and one of the police.
local function pick(fits)
    for _, item in ipairs(locks.doors) do
        local door = item.door
        if (door.floor or 0) == 0 and fits(item, door) then
            for side = -1, 1, 2 do
                local x, z = door.x + 1.1 * side * door.sin, door.z + 1.1 * side * door.cos
                if not world:blocked(x, z, 0.3) then
                    s:put(ben, x, z)
                    ben.state.floor = 0
                    if require("games.linden.klint.kcpd.access").door(world, ben) == door then return door, x, z end
                end
            end
        end
    end
    error("No such door")
end
local function use(player)
    sim.tick = sim.tick + 30
    return sim:action(player, "use")
end

-- The clinic looks after the first door, so somebody may lock it.
Scene.shift(doctor, 8)
for _, base in ipairs({false, 1}) do
    local door, x, z = pick(function(item) return (item.base or false) == base and item.door.leaves and item.door.style ~= "gate" end)
    if not base then locks:keep({key = Locks.key(door), job = 2, lowest = doctor.rank.id, name = "Test"}) end
    open[door.lockId] = true
    s:put(officer, Scene.field.x, Scene.field.z)

    -- Only the crowbar in both hands opens it, and only for somebody who stays.
    s:pocket(ben, {crowbar = 1})
    use(ben)
    assert(open[door.lockId] and not police.tasks[ben])
    f:action(ben, "use " .. Kit.at(ben.economy.pocket, "crowbar"), "drawn")
    f.sent = {}
    assert(use(ben) and s:answer(ben, "task")[1] == "task pry 12")
    s:run(3)
    local there = {x = ben.x, z = ben.z}
    s:put(ben, ben.x + door.sin * 2, ben.z + door.cos * 2)
    s:run(0.2)
    assert(s:answer(ben, "refused")[1] == "refused left" and open[door.lockId] and not open[door.brokenId])
    s:put(ben, there.x, there.z)
    assert(use(ben))
    f.sent = {}
    s:run(12.2)
    assert(s:answer(ben, "done") and not open[door.lockId] and open[door.brokenId])
    assert(s:answer(officer, "alarm") and not s:answer(ida, "alarm"), "The police hears of it")
    s:run(1)
    assert(Breach.gap(world, door) > 0 and Motion.state(world, door).phase > 0)
    assert(not Breach.sealed(world, door) and world.breakable[door.brokenId] == door)

    -- A broken door opens for everybody and locks for nobody without repair.
    f:action(ben, "use " .. Kit.at(ben.economy.pocket, "crowbar"), "holstered")
    s:ask(ben, "mend")
    assert(open[door.brokenId] and not police.tasks[ben])

    -- The police closes and seals it. It stays that way without anybody on duty.
    s:put(ben, Scene.field.x, Scene.field.z)
    s:put(officer, x, z)
    officer.state.floor = 0
    s:accepted(officer, "mend")
    s:refused(officer, "unseal", "gone")
    s:run(8.2)
    local keeper = locks:may(officer, door)
    assert(open[door.lockId] and not open[door.id] and (open[door.brokenId] == nil) == keeper)
    if not keeper then
        assert(Breach.sealed(world, door))
        s:refused(officer, "mend", "gone")
        Scene.shift(officer)
        Scene.shift(chief)
        sim.service.jobs:update()
        locks:release(sim.players)
        assert(Breach.sealed(world, door))
        Scene.shift(chief, 5)
        Scene.shift(officer, 1)
        s:accepted(officer, "unseal")
        assert(not open[door.lockId] and open[door.brokenId])

        -- The key of whoever looks after the door repairs it, and it is as good as new.
        s:put(officer, Scene.field.x, Scene.field.z)
        s:put(doctor, x, z)
        doctor.state.floor = 0
        assert(sim:action(doctor, "lock") and police.tasks[doctor])
        s:run(8.2)
        assert(open[door.lockId] and not open[door.brokenId])
        s:put(doctor, Scene.field.x, Scene.field.z + 20)
    end
    open[door.lockId], open[door.brokenId] = nil, nil
end

-- The locksmith opens cuffs for cash, as long as no officer is around.
local post = Locksmith.list[1]
local function visit(player, distance)
    s:put(player, post.x + math.sin(post.yaw) * distance * -1, post.z - math.cos(post.yaw) * distance)
    player.state.floor = 0
end
visit(ben, 1.2)
s:put(officer, Scene.field.x, Scene.field.z)
s:put(chief, Scene.field.x, Scene.field.z + 9)
assert(world:blocked(post.x, post.z, 0.3) and not world:blocked(ben.x, ben.z, 0.3), "He stands in a free spot")
police.bonds:cuff(ben, 2)
police.bonds:watch(ben, {radius = 2500, x = ben.x, z = ben.z, place = "Zinkhof", officer = "Emil", at = 0})
ben.economy.cash = 20000
assert(use(ben))
s:run(5)
visit(officer, 6)
f.sent = {}
s:run(0.2)
assert(s:answer(ben, "refused")[1] == "refused watched" and ben.state.cuffs == 2 and ben.economy.cash == 20000)
assert(not use(ben))
s:put(officer, Scene.field.x, Scene.field.z)
local database = police.exhibits.database
police.exhibits.database = {failed = true}
assert(not use(ben) and ben.state.cuffs == 2 and ben.economy.cash == 20000, "Nobody pays for what a restart forgets")
police.exhibits.database = database
assert(use(ben))
s:run(15.2)
assert(not ben.state.cuffs and ben.economy.cash == 20000 - Locksmith.price and s:answer(ben, "told")[1] == "told picked")
assert(ben.state.monitor == 1, "He leaves the monitor alone")
assert(f.inbox[ben.id].economy.state.cash == ben.economy.cash)
police.bonds:cuff(ben, 1)
ben.economy.cash = 500
assert(use(ben))
s:run(15.2)
assert(not ben.state.cuffs and ben.economy.cash == 0)
police.bonds:watch(ben)

-- The monitor stays on across a disconnect. Each way out of the area raises one alarm, the border itself does not flutter.
s:put(ben, Scene.field.x, Scene.field.z)
s:face(officer, ben)
s:accepted(officer, "tag " .. ben.id .. " 25")
local function alarms()
    local count = 0
    for _, entry in ipairs(police.records.journal.list or {}) do if entry.action == "Alarm" then count = count + 1 end end
    return count
end
s:put(officer, Scene.field.x, Scene.field.z + 9)
s:put(ben, Scene.field.x + 25.5, Scene.field.z)
f.sent = {}
s:run(1)
assert(ben.state.monitor == 2 and s:answer(ben, "told")[1] == "told alarm")
assert(s:answer(officer, "monitors")[2]:match("^" .. ben.id .. "\t2\t") and not s:answer(ida, "monitors"))
s:put(ben, Scene.field.x + 24.5, Scene.field.z)
s:run(1)
assert(ben.state.monitor == 2)
sim:leave(ben.id)
ben = f:join(3, "Ben")
assert(ben.state.monitor == 1)
s:put(ben, Scene.field.x, Scene.field.z)
s:run(1)
assert(ben.state.monitor == 1)

-- The file of the person shows the monitor and changes its radius from afar.
local function file(player, message)
    f.sent = {}
    f:send(player, "file " .. message)
    for i = #f.sent, 1, -1 do
        if f.sent[i][1] == player.id and f.sent[i][2]:match("^file") then return f.sent[i][2] end
    end
end
assert(file(officer, "person " .. ben.number):find("25", 1, true))
file(officer, "radius " .. ben.number .. " 30")
assert(police.bonds:zone(ben.number).radius == 25)
file(officer, "radius " .. ben.number .. " 1000")
assert(police.bonds:zone(ben.number).radius == 1000 and s:answer(ben, "told")[1] == "told tag 1000")
file(doctor, "radius " .. ben.number .. " 50")
assert(police.bonds:zone(ben.number).radius == 1000)
s:close()
