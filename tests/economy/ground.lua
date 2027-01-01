local Bags = require("games.linden.economy.bags")
local Cells = require("games.linden.ground.cells")
local Fixture = require("tests.economy.fixture")
local Game = require("games.linden")
local Kit = require("tests.luggage")
local Profiles = require("engine.profiles")
local Protocol = require("engine.protocol")
local Record = require("games.linden.economy.record")
local directory = os.tmpname()
os.remove(directory)
assert(os.ensureDirectory(directory))
local f = Fixture.new(Profiles.new(directory))
local p, inbox = f:join(1, "Nora")
local q, other = f:join(2, "Emil")

-- Every bag in the world and on all players exactly once, with the units inside.
local function census(fixture)
    local keys, units = {}, 0
    local function count(thing)
        if thing.slots then
            assert(not keys[thing.key], thing.key)
            keys[thing.key] = true
        else
            units = units + thing.count
        end
    end
    for _, player in pairs(fixture.sim.players) do
        for _, root in ipairs({"pocket", "worn", "locker"}) do
            if player.economy[root] then Bags.each(player.economy[root], count) end
        end
    end
    for _, cell in pairs(fixture.sim.service.ground.cells) do
        for _, entry in pairs(cell) do
            count(entry.bag)
            Bags.each(entry.bag, count)
        end
    end
    return units
end
local function near(fixture, player, x, z, yaw)
    player.x, player.z, player.yaw = x, z, yaw or 0
    player.state.floor = 0
    fixture.sim.interest:update(player)
end

near(f, p, 0, 5)
near(f, q, 0.6, 3.2, math.pi)
local pack = Kit.pack(p.economy, {apple = 3, shopping = 1})
local key = pack.key
assert(f.sim.profiles:save(p))
local total = census(f)
f:advance(1)
assert(p.state.gear.back == "pack" and Game.state.decode(Game.state.encode(p.state)).gear.back == "pack")

-- Laying down moves the whole bag at once. Everybody nearby learns its kind and place, nobody its content.
f:action(p, "lay pocket 1", "loose")
f:action(p, "lay worn 2", "missing")
for _, field in ipairs({"car", "ragdoll", "carry", "climb", "lift", "bed", "activity"}) do
    p.state[field] = 1
    f:action(p, "lay worn 1", "busy")
    p.state[field] = nil
end
p.wading = true
f:action(p, "lay worn 1", "busy")
p.wading, f.sent = nil, {}
local e = f:action(p, "lay worn 1", "laid")
assert(not Kit.worn(e, "back") and census(f) == total)
local spot = assert(inbox.ground[key])
assert(spot.id == "pack" and spot.floor == 0 and (spot.x-p.x)^2 + (spot.z-p.z)^2 < 1.1)
assert(other.ground[key].x == spot.x)
for _, message in ipairs(f.sent) do
    assert(message[1] == p.id or not message[2]:find("(", 1, true))
end
f:advance(1)
assert(not p.state.gear)
f:action(p, "lay worn 1", "missing")

-- Anybody in reach may look inside, take and add things. Walls, floors and distance keep others out.
f:action(q, "view " .. key, "ready")
assert(other.economy.state.ground.key == key and Kit.count(other.economy.state.ground, "apple") == 3)
local function ask(player, action, status)
    local now = f.inbox[player.id].economy.state
    f:send(player, ("econ %s %s"):format(require("games.linden.ground.opened").revision(now), action))
    local answer = f.inbox[player.id].economy
    assert(answer.status == status, action .. " returned " .. answer.status .. " instead of " .. status)
    return answer.state
end
f:action(p, "view " .. key, "ready")
local apple = Kit.at(Kit.fill("pack", {shopping = 1, apple = 3}), "apple"):match("%d+$")
apple = tonumber(Kit.at(inbox.economy.state.ground, "apple"):match("%d+$"))

-- Two people grab the same apple. The first one gets it, the second one only a fresh view.
local stale = require("games.linden.ground.opened").revision(other.economy.state)
e = ask(p, ("drop %s %d pocket 0"):format(key, apple), "moved")
assert(Kit.count(e.pocket, "apple") == 1 and census(f) == total)
assert(Kit.count(other.economy.state.ground, "apple") == 2)
f:send(q, ("econ %s drop %s %d pocket 0"):format(stale, key, apple))
assert(other.economy.status == "changed" and Kit.count(q.economy.pocket, "apple") == 0 and census(f) == total)
ask(q, ("drop %s %d pocket 0"):format(key, apple + 1), "moved")
ask(q, ("drop pocket 1 %s 0"):format(key), "moved")
assert(census(f) == total and Kit.count(inbox.economy.state.ground, "water") == 1)
ask(q, "use " .. key .. " 1", "carry")
ask(q, "lay " .. Kit.at(other.economy.state.ground, "shopping"), "carry")

-- A failed write leaves both sides alone.
local replace = os.replace
local before = Record.encode(q.economy)
os.replace = function() return false end
ask(q, "drop pocket 2 " .. key .. " 0", "error")
ask(q, "lift " .. key .. " worn 0", "error")
os.replace = replace
assert(Record.encode(q.economy) == before and census(f) == total)

q.state.floor = 1
ask(q, "drop pocket 2 " .. key .. " 0", "missing")
f:action(q, "view " .. key, "gone")
near(f, q, 0, 9)
f:action(q, "view " .. key, "gone")
f:action(q, "lift " .. key .. " worn 0", "gone")
near(f, q, 0.6, 3.2, math.pi)

-- Full hands refuse a second bag. A free place takes it with everything inside, and it vanishes for everybody.
Kit.wear(q.economy, "back", Bags.new("pack"))
Kit.wear(q.economy, "left", Bags.article("coffee"))
Kit.wear(q.economy, "right", Bags.article("coffee"))
total = census(f)
f:send(q, "econ lift " .. key)
assert(other.alert.detail == "Deine Hände sind voll." and census(f) == total)
f:action(q, "lift " .. key .. " worn 1", "full")
q.economy.worn.slots[4] = nil
total = census(f)
f:send(q, "econ lift " .. key)
assert(Kit.worn(q.economy, "right").key == key and census(f) == total)
assert(not inbox.ground[key] and not other.ground[key] and not inbox.economy.state.ground)
f:action(p, "lift " .. key .. " worn 0", "gone")

-- Logout, an abrupt end of the server and a new start change nothing about it. Nothing ever clears it away.
f:action(q, "lay worn 4", "laid")
local stored = f.store:read(Cells.name(Cells.index(other.ground[key].x, other.ground[key].z)))
assert(stored and stored:find(key, 1, true))
f.sim:leave(p.id)
f.sim:leave(q.id)
local g = Fixture.new(Profiles.new(directory))
p, inbox = g:join(5, "Nora")
q, other = g:join(6, "Emil")
near(g, p, 0, 5)
near(g, q, 0.6, 3.2, math.pi)
g:advance(1)
g.sim.service:look()
assert(inbox.ground[key] and other.ground[key] and census(g) == total)

-- Kill the server at every step of the booking. Afterwards the bag is either still there or completely picked up.
local function crash(step)
    local done, remove = 0, os.remove
    os.replace = function(from, to)
        done = done + 1
        return done < step and replace(from, to)
    end
    os.remove = function(path)
        if path:find("%.txn$") and done < step then done = done + 1 end
        if path:find("%.txn$") and done >= step then return false end
        return remove(path)
    end
    g:send(p, "econ lift " .. key)
    os.replace, os.remove = replace, remove
    g = Fixture.new(Profiles.new(directory))
    p, inbox = g:join(5, "Nora")
    q, other = g:join(6, "Emil")
    near(g, p, 0, 5)
    g.sim.service:look()
    assert(census(g) == total, step)
    return Kit.worn(p.economy, "back") ~= nil
end
assert(not crash(1))
for step = 2, 5 do
    assert(crash(step), step)
    assert(Kit.worn(p.economy, "back").key == key and not inbox.ground[key])
    g:action(p, "lay worn 1", "laid")
    assert(census(g) == total)
end

-- A bag on the floor above stays there.
g:action(p, "lift " .. key .. " worn 0", "lifted")
assert(not p.opened)

-- A damaged square refuses new bags instead of overwriting what it holds.
local name = Cells.name(Cells.index(p.x, p.z))
g.sim:leave(p.id)
g.sim:leave(q.id)
assert(Cells.decode(g.store:read(name)))
assert(g.store:write(name, "ground1\nbroken\n"))
g = Fixture.new(Profiles.new(directory))
p, inbox = g:join(1, "Nora")
near(g, p, 0, 5)
g:action(p, "lay worn 1", "error")
assert(Kit.worn(p.economy, "back").key == key and g.store:read(name) == "ground1\nbroken\n")

-- The names of squares are out of reach for players, and a square never becomes too large to read.
assert(not Protocol.validName(name) and not g.sim:join(9, name))
local entries, line = {}, ("x"):rep(1000) .. "\n"
for i = 1, 262 do entries["k" .. i] = {line = line} end
assert(not Cells.encode(entries, "more", line) and Cells.encode(entries, "k1", nil))

for _, file in ipairs({g.store:path("Nora"), g.store:path("Emil"), g.store:path(name)}) do os.remove(file) end
os.remove(directory)
