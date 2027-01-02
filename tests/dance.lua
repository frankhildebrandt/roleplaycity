if not ... then package.path = "./?/init.lua;" .. package.path end
local Game = require("games.linden")
local Acts = require("games.linden.activities")
local Catalog = require("games.linden.gestures.catalog")
local Dance = require("games.linden.gestures.dance")
local Protocol = require("engine.protocol")
local Legacy = require("tests.legacy")
local hurt = require("games.linden.influence.catalog").hurt.index
local play, stop, dt = "emote:13", "dance:stop", 1 / 60
local world = {grid = {edge = 25000}, blocked = function() return false end, incline = function() end,
               openDoorsNear = function() end}

-- Send a view to a second player. The native audience uses deltas, plain LuaJIT sends full rows.
local viewer = Game.spawn(2, "Jo")
local view = {tick = 0, game = Game, world = world, count = 2, players = {[2] = viewer}, interest = {}}
view.present = view.players
local previous, history
function view.interest:near(player, radius, send)
    send(view.players[1])
    send(viewer)
end

local function peer(p)
    view.players[1], view.tick = p, view.tick + 4
    viewer.x, viewer.z = p.x + 1, p.z
    local data, frame = Protocol.snapshot(view, viewer, nil, previous)
    local seen = assert(Protocol.readSnapshot(data, Game, history))
    assert(seen.players[2].name == viewer.name and seen.players[2].state.wave == 0)
    history, previous = {[view.tick] = seen}, frame
    return seen.players[1].state
end

local function command(p, action)
    return Game.action(world, p, {p}, action or play)
end

-- The original palette fills exactly twelve slots per walk. Even the last one keeps its bytes.
local names = {"Winken", "Nicken", "Kopf schütteln", "Daumen hoch", "Zeigen", "Schulterzucken",
               "Verbeugen", "Salutieren", "Klatschen", "Hände hoch", "Augen abschirmen", "Herz"}
local p = Game.spawn(1, "Mila")
for id, name in ipairs(names) do
    assert(Catalog.emote[id] == name)
    for walk = 1, 6 do
        assert(command(p, "walk:" .. walk) and command(p, "emote:" .. id))
        local state = peer(p)
        assert((state.emote or 1) == id and (state.walk or 1) == walk)
    end
end
assert(Game.state.encode(p.state):sub(-10) == ":017000000")
Acts.tick(p, 2)
assert(not command(p, "emote:41") and not command(p, "emote:255") and command(p))
assert(Game.state.encode(p.state):sub(-6) == ":~0D00")
Acts.tick(p, 0.5)
local start = p.dance
assert(not command(p) and p.dance == start and peer(p).wave == 1.5, "Duplicate start changed the beat")
assert(command(p, "wave") and peer(p).emote == 1)
assert(not command(p, stop) and not command(p) and peer(p).emote == 1)
Acts.tick(p, 2)
-- A hand action without a gesture keeps its place beside the dances.
local old = Game.spawn(1, "Mila").state
old.emote, old.activity, old.remaining = 9, 5, 2
local idle = assert(Game.state.decode(Game.state.encode(old)))
assert(idle.emote == 9 and idle.activity == 5 and idle.remaining == 2)

-- Every dance reaches the others on every floor, with room for far more than there are today.
local ids = {Dance.last}
for id = Dance.first, 511 do ids[#ids + 1] = id end
for _, id in ipairs(ids) do
    for floor = 0, 6 do
        local s = Game.spawn(1, "Mila").state
        s.emote, s.wave, s.floor, s.walk, s.legPose = id, 1.25, floor, 4, 3
        s.tempo = id % 3 > 0 and 40 + id % 261 or nil
        local back = assert(Game.state.decode(Game.state.encode(s)))
        assert(back.tempo == s.tempo)
        assert(back.emote == id and back.wave == 1.25 and back.walk == 4 and back.legPose == 3 and not back.activity)
        s.wave = 0
        back = assert(Game.state.decode(Game.state.encode(s)))
        assert(not Dance.is(back.emote), "An ended dance still shows")
    end
end

-- Nobody accepts a broken dance: a wrong length, a short gesture, an impossible tempo, or one without a running gesture.
do
    local s = Game.spawn(1, "Mila").state
    s.wave = 1.25
    local plain = Game.state.encode(s)
    assert(Game.state.decode(plain .. ":~0D00") and Game.state.decode(plain .. ":~__4i"))
    for _, tail in ipairs({":~", ":~0D", ":~0D000", ":~0C00", ":~0D0A", ":~0D4j", ":~0D__", ":~0D00:~0D00", ":~0D0~"}) do
        assert(not Game.state.decode(plain .. tail), tail)
    end
    s.emote = 5
    assert(not Game.state.decode(Game.state.encode(s) .. ":~0D00"))
    s.emote, s.wave = nil, 0
    assert(not Game.state.decode(Game.state.encode(s) .. ":~0D00"))
end

-- Cross four-beat boundaries at each floor's clock resolution. The gesture never moves the player.
for floor = 0, 6 do
    local q = Game.spawn(1, "Mila")
    local x, z, yaw = q.x, q.z, q.yaw
    q.state.floor, q.state.walk, q.state.legPose = floor, 4, 3
    assert(command(q))
    for tick = 1, 360 do
        Game.step(world, q, nil, dt)
        assert(q.x == x and q.z == z and q.yaw == yaw and q.speed == 0)
        if tick % 4 == 0 then
            local s = peer(q)
            assert(s.emote == 13 and not s.activity and not s.remaining and s.walk == 4 and s.legPose == 3)
            assert(math.abs(s.wave - (2 - tick % 120 * dt)) < 0.003)
        end
    end
    assert(command(q, stop) and not command(q, stop) and peer(q).wave == 0)
end

-- A state that takes over during a dance must also prevent it from starting.
local function blocks(group, field, value)
    local q = Game.spawn(1, "Mila")
    assert(Acts.play(q, play))
    local object = group and q[group] or q
    object[field] = value
    Acts.tick(q, dt)
    assert(not q.state.emote and q.state.wave == 0 and not Acts.play(q, play), field)
    assert(object[field] == value)
end
for _, key in ipairs({"sitting", "car", "bed", "carry", "device", "ragdoll", "weapon", "aim", "climb"}) do
    blocks("state", key, 1)
end
for id = 1, 7 do blocks("state", "activity", id) end
blocks(nil, "speed", Dance.swift)
for _, key in ipairs({"wounds", "attack", "flight", "call", "wading"}) do blocks(nil, key, 1) end
blocks("state", "lift", 0)
blocks("state", "depth", 0)
blocks("state", "influence", hurt)
blocks("economy", "rest", 1)
blocks(nil, "move", {x = 0, z = -1, run = true})
assert(command(p))
Acts.tick(p, dt, {x = 1, z = 0})
assert(p.state.wave > 0 and p.dance, "A few steps end the dance")
Acts.tick(p, dt, {x = 1, z = 0, control = true})
assert(p.state.wave == 0 and not command(p, stop) and command(p))
p.tradeTick = 21
Acts.tick(p, dt)
assert(p.state.wave == 0 and command(p))
p.x = p.x + 8
Acts.tick(p, dt)
assert(p.state.wave == 0 and not p.dance and command(p))
p.state.floor = 1
Acts.tick(p, dt)
assert(p.state.wave == 0 and command(p) and command(p, "watch"))
assert(p.state.wave == 0 and p.state.activity == 5 and not command(p))
assert(not command(p, stop) and p.state.activity == 5)

-- Two people who start at different moments share the beat of the server, and so does a change of dance.
local timed = {grid = world.grid, blocked = world.blocked, incline = world.incline, openDoorsNear = world.openDoorsNear,
               time = 7.3}
local first, second = Game.spawn(1, "Mila"), Game.spawn(2, "Jo")
assert(Game.action(timed, first, {first}, play))
for tick = 1, 50 do
    timed.time = 7.3 + tick * dt
    Game.step(timed, first, nil, dt)
end
assert(Game.action(timed, second, {second}, play))
assert(math.abs(first.state.wave - second.state.wave) < 1e-9)
assert(math.abs(first.state.wave - (2 - timed.time % 2)) < 1e-9)

-- All generations of the character record remain readable. The clock and the transient pose stay out.
local q = Game.spawn(1, "Mila")
q.created, q.characterName, q.characterAge, q.ink = true, "Mila West", 26, "1111000"
q.state.walk = 6
local standing = assert(Game.profile.encode(q))
q.state.legPose = 3
local crossed = assert(Game.profile.encode(q))
assert(command(q) and Game.profile.encode(q) == crossed)
for version = 1, 8 do
    local data = version < 7 and Legacy(standing, version) or version == 7 and standing or crossed
    local back = Game.spawn(1, "Mila")
    assert(Game.profile.restore(world, back, {}, data, Game.radius))
    local s = back.state
    assert(s.look == q.state.look and s.wave == 0 and not s.emote)
    assert(s.walk == (version < 3 and 1 or 6) and s.legPose == (version == 8 and 3 or nil))
    assert(command(back) and peer(back).emote == 13)
    if version >= 7 then assert(Game.profile.encode(back) == data) end
end

if not ... then print("PASS dance | gesture IDs, snapshots, interruptions and profiles 1–8") end
