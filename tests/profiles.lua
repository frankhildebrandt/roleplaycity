local Admissions = require("engine.admissions")
local Profiles = require("engine.profiles")
local Protocol = require("engine.protocol")
local Simulation = require("engine.simulation")
local Game = require("games.linden")
local Look = require("games.linden.character.look")
local Holdings = require("tests.holdings")
local legacy = require("tests.legacy")
local Save = require("games.linden.character.save")
assert(Game.profile == Save)

local function memory()
    local store = {records = {}, writes = 0}
    function store:read(name) return self.records[name] end
    function store:write(name, data)
        if self.failed then return false end
        self.records[name], self.writes = data, self.writes + 1
        return true
    end
    return store
end

local function registered(player)
    player.created, player.characterName, player.characterAge = true, "Jule Weiß-Müller", 32
    return player
end

-- A reserved temporary file keeps this test independent of any configured profile directory.
local function files()
    assert(not Profiles.new(nil) and not pcall(Profiles.new, ""))
    local store = Profiles.new("unused")
    assert(store:path("Jule") ~= store:path("jule"))
    assert(not store:path("../Jule") and not store:path("") and not store:path(string.rep("x", 17)))
    local path = os.tmpname()
    function store:path() return path end
    local first = assert(Save.encode(Game.spawn(1, "Jule")))
    local visitor = registered(Game.spawn(2, "Jule"))
    visitor.resetUsed = true
    local last = assert(Save.encode(visitor))
    assert(store:write("Jule", first) and store:read("Jule") == first)
    local stale = assert(io.open(path .. ".tmp", "wb"))
    assert(stale:write("partial") and stale:close())
    assert(store:read("Jule") == first)
    assert(store:write("Jule", last) and store:read("Jule") == last)
    assert(not store:write("Jule", string.rep("x", Profiles.limit + 1)) and store:read("Jule") == last)
    assert(store:archive("Jule", "dead-1") and not store:read("Jule") and not store:archive("Jule", "dead-1"))
    local aside = assert(io.open(path .. ".dead-1", "rb"))
    assert(aside:read("*a") == last and aside:close())
    -- A second record under the same label never replaces the first one.
    assert(store:write("Jule", first) and store:archive("Jule", "dead-1") and not store:read("Jule"))
    aside = assert(io.open(path .. ".dead-1", "rb"))
    assert(aside:read("*a") == last and aside:close() and os.remove(path .. ".dead-1"))
    aside = assert(io.open(path .. ".dead-1-2", "rb"))
    assert(aside:read("*a") == first and aside:close() and os.remove(path .. ".dead-1-2"))
    local oversized = assert(io.open(path, "wb"))
    assert(oversized:write(string.rep("x", Profiles.limit + 1)) and oversized:close())
    local data, err = store:read("Jule")
    assert(not data and err and os.remove(path))
    data, err = store:read("Jule")
    assert(not data and not err)
end

-- Spending the reset survives a disconnect before the replacement character is registered.
local function reset()
    local store = memory()
    local old = Save.encode(registered(Game.spawn(1, "Jule")))
    store.records.Jule = legacy(old, 1)
    assert(store.records.Jule:match("^linden1 "))
    local sim = Simulation.new(Game, store)
    local player = assert(sim:join(1, "Jule"))
    assert(player.created and player.resetUsed == false and store.records.Jule == old)
    player.created, player.resetUsed = false, true
    sim:leave(1)
    sim = Simulation.new(Game, store)
    player = assert(sim:join(2, "Jule"))
    assert(player.resetUsed == true and not player.created and not player.characterName and not player.characterAge)
    registered(player)
    assert(sim:flush())
    local back = assert(Simulation.new(Game, store):join(3, "Jule"))
    assert(back.created and back.resetUsed == true and back.characterName == player.characterName)
end

-- Restore by authenticated name before interest indexing, even after losing the gateway session.
local function reconnect()
    local store, name = memory(), "U_0123456789-ABC"
    local sim = Simulation.new(Game, store)
    local first = assert(sim:join(1, name))
    assert(not first.restored and not first.created and store.writes == 1)
    assert(not sim:join(2, name) and sim.count == 1)
    first.characterName = "Draft"
    sim:leave(1)
    assert(not store.records[name]:find("Draft") and store.writes == 1)
    local p = assert(sim:join(4, name))
    assert(p.restored and p.created == false and not p.characterName)
    registered(p)
    local outfit = Look.neutral()
    p.closet = Holdings.initial(Look.encode(outfit))
    outfit.hat = 2
    p.closet, p.state.look = Holdings.add(p.closet, outfit), Look.encode(outfit)
    assert(sim:action(p, "travel:kap"))
    p.state.mode, p.state.wave, p.state.device = 3, 1, 2
    p.number, p.contacts, p.call, p.move = "private", {private = true}, "private", {x = 1, z = 0}
    local admissions = {nextCheck = 0, name = function() end}
    local host = {disconnect = function(_, id) assert(id == p.id) end}
    Admissions.refresh(admissions, {host = host, sim = sim}, 0)
    assert(sim.count == 0 and not store.records[name]:find("private"))
    sim = Simulation.new(Game, store)
    assert(not sim:join(p.id, "Replacement").restored)
    local back = assert(sim:join(8, name))
    assert(back.restored and back.created and back.characterName == p.characterName and back.characterAge == 32)
    assert(back.x == p.x and back.z == p.z and back.yaw == p.yaw and back.state.mode == 3)
    assert(Holdings.same(back.closet, p.closet) and back.state.look == p.state.look)
    assert(not back.number and not back.contacts and not back.call and not back.move)
    assert(back.state.wave == 0 and not back.state.device and back.speed == 0)
    assert(Protocol.readSnapshot(Protocol.snapshot(sim, back), Game).players[back.id])
    assert(not Protocol.snapshot(sim, back):find(back.closet[1].name, 1, true))
    back.x = back.x + 0.1
    assert(sim:flush() and store.records[name] == Save.encode(back))
end

local function seating()
    local sim = Simulation.new(Game, memory())
    local function sit(id, name)
        local p = registered(sim:join(id, name))
        p.x, p.z = -2.1, -2.6
        assert(sim:action(p, "use") and p.state.sitting)
        return p
    end
    local first = sit(1, "Anna")
    sim:leave(1)
    local back = assert(sim:join(2, "Anna"))
    assert(back.state.sitting and back.x == first.x and back.z == first.z and back.yaw == first.yaw)
    assert(sim:action(back, "use") and not back.state.sitting and back.x == -2.1 and back.z == -2.6)
    for _ = 1, 8 do sim:step() end
    assert(sim:action(back, "use") and back.state.sitting)
    sim:leave(2)
    local other = sit(1, "Ben")
    back = assert(sim:join(2, "Anna"))
    assert(not back.state.sitting and not back.standing and not sim.world:blocked(back.x, back.z, Game.radius))
    assert((other.x - back.x)^2 + (other.z - back.z)^2 < 3^2)
end

-- A chosen way of sitting survives a new session. Automatic leaves the record as it was.
local function crossing()
    local sim = Simulation.new(Game)
    local p = registered(Game.spawn(1, "Mila"))
    local plain = assert(Save.encode(p))
    for seat = 2, 3 do
        p.state.legPose = seat
        local record, back = assert(Save.encode(p)), Game.spawn(1, "Mila")
        assert(record == "linden8 " .. seat .. " " .. plain)
        assert(Save.restore(sim.world, back, {}, record, Game.radius) and back.state.legPose == seat)
        assert(Save.encode(back) == record)
    end
    assert(not Save.restore(sim.world, Game.spawn(1, "Mila"), {}, "linden8 4 " .. plain, Game.radius))
    p.state.legPose = 4
    assert(not Save.encode(p))
    p.state.legPose = nil
    assert(Save.encode(p) == plain)
end

local function positions()
    local sim = Simulation.new(Game, memory())
    local p = registered(sim:join(1, "Erik"))
    local function resume(x, z, floor)
        p.x, p.z, p.state.floor = x, z, floor
        sim:leave(1)
        p = assert(sim:join(1, "Erik"))
        assert(p.restored and p.created)
    end
    local site = sim.world.objects.polizeiSites[1]
    for floor = 1, 4 do
        local u, v = -3.13, 1.4
        if floor > 2 then u, v = -5.18, 3 end
        local x, z = site.x + u * site.c - v * site.s, site.z - u * site.s - v * site.c
        resume(x, z, floor)
        assert(p.state.floor == floor and p.x == x and p.z == z)
    end
    for _, tower in ipairs(require("games.linden.island.buildings")) do
        if tower.kind == "lookout" then
            for floor = 1, 4 do
                local x = tower.x + tower.facing * 0.73
                local z = tower.z - tower.facing * (floor == 1 and 2.4 or 0)
                resume(x, z, floor)
                assert(p.state.floor == floor and p.x == x and p.z == z)
            end
        end
    end
    resume(0, 6, 2)
    assert(p.state.floor == 0 and p.x == 0 and p.z == 6)
    local solids = sim.world.grid:at(0, 6).solids
    solids[#solids + 1] = {x = 0, z = 6, w = 1, d = 1, h = 2}
    resume(0, 6, 0)
    assert(not sim.world:blocked(p.x, p.z, Game.radius) and p.x^2 + (p.z - 6)^2 < 2^2)
    resume(sim.world.grid.edge + 1, 0, 0)
    assert(p.state.floor == 0 and not sim.world:blocked(p.x, p.z, Game.radius))
end

-- The new facades occupy land where a player could have logged out in 2026.12.4.
local function streets()
    local sim = Simulation.new(Game)
    local p = registered(Game.spawn(1, "Mila"))
    for _, site in ipairs(require("games.linden.island.neighbours")) do
        p.x, p.z = site.x, site.z
        local record = assert(Save.encode(p))
        local first = Game.spawn(1, p.name)
        assert(Save.restore(sim.world, first, {}, record, Game.radius))
        local dx, dz = first.x - site.x, first.z - site.z
        local front = (site.yaw == 0 and dz or dx) * site.facing
        assert(front > 5 and front < 8 and dx^2 + dz^2 < 64, site.street)
        assert(not sim.world:blocked(first.x, first.z, Game.radius))
        local nextPlayer = Game.spawn(2, "Sven")
        assert(Save.restore(sim.world, nextPlayer, {first}, record, Game.radius))
        assert((nextPlayer.x - first.x)^2 + (nextPlayer.z - first.z)^2 >= (2 * Game.radius)^2)
        assert((nextPlayer.x - site.x)^2 + (nextPlayer.z - site.z)^2 < 100, site.street)
        assert(nextPlayer.characterName == p.characterName and nextPlayer.state.look == p.state.look)
    end
end

-- A full offline crowd gets one checkpoint each and idle sessions produce no extra writes.
local function checkpoints()
    local store = memory()
    local sim = Simulation.new(Game, store)
    for id = 1, Game.capacity do sim:join(id, "Guest" .. id).state.mode = 1 end
    for _ = 1, 1200 do
        local before = store.writes
        sim:step()
        assert(store.writes - before <= 1)
    end
    assert(store.writes == 2 * Game.capacity)
    local last = sim.players[Game.capacity]
    last.state.mode, store.failed = 3, true
    sim:leave(last.id)
    assert(not sim:flush())
    store.failed = false
    assert(sim:flush() and sim:join(last.id, last.name).state.mode == 3)
end

local function malformed()
    local store = memory()
    local sim = Simulation.new(Game, store)
    local p = registered(Game.spawn(1, "Mila"))
    local data = legacy(assert(Save.encode(p)), 2)
    assert(data:match("^linden2 "))
    for _, bad in ipairs({
        "return {created=true}", data:sub(1, -2), data .. "extra", data:gsub("linden2", "linden3"),
        data:gsub("linden2 0", "linden2 2"), data:gsub("linden2 0 %S+", "linden2 0 " .. string.rep("_", 29)),
        data:gsub(" %x+ 2 0", " zz 2 0"),
        data:gsub(" 2 0\n", " 4 0\n"), data:gsub("\n%-0.5 ", "\n1e999 "), (data:gsub("32 Jule", "17 Jule")),
    }) do
        assert(not Save.restore(sim.world, Game.spawn(1, "Mila"), {}, bad, Game.radius))
    end
    p.characterAge = nil
    assert(not Save.encode(p))
    store.records.Mila = "unknown format"
    assert(not sim:join(1, "Mila") and sim.count == 0 and store.writes == 0)
end

assert(Simulation.new(Game):flush())
files()
reset()
reconnect()
seating()
crossing()
positions()
streets()
checkpoints()
malformed()

require("tests.save_faults")
