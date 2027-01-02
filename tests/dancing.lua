if not ... then package.path = "./?/init.lua;" .. package.path end
local Game = require("games.linden")
local Acts = require("games.linden.activities")
local Choreo = require("games.linden.dancing.choreo")
local Dancing = require("games.linden.dancing")
local Emotes = require("games.linden.character.animation.emotes")
local Forms = require("games.linden.dancing.forms")
local Styles = require("games.linden.character.animation.dances")
local Travel = require("games.linden.dancing.travel")
local dt, abs = 1 / 60, math.abs

-- An empty floor with a clock. "floor.step" moves everybody one tick and keeps what the server sent to each player.
local function open(time, ...)
    local floor = {grid = {edge = 25000, at = function() end}, time = time, players = {}, mail = {}, moves = {}, open = {}, objects = {}}
    function floor:blocked() return false end
    function floor:incline() end
    function floor:openDoorsNear() end
    function floor:height() return 0 end
    function floor:solids() end
    function floor:move(player, dx, dz) player.x, player.z = player.x + dx, player.z + dz end
    floor.terrain = {level = function() return 0 end, blocked = function() return false end, height = function() return 0 end}
    for i, place in ipairs({...}) do
        local player = Game.spawn(i, "Tanz" .. i)
        player.x, player.z, player.yaw = place[1], place[2], place[3] or 0
        floor.players[i] = player
    end
    function floor.step(seconds, watch)
        for _ = 1, math.floor((seconds or dt) / dt + 0.5) do
            floor.time = floor.time + dt
            for i, player in ipairs(floor.players) do
                Game.step(floor, player, floor.moves[i], dt)
                Dancing.report(player, function(id, text) floor.mail[id] = text end)
            end
            if watch then watch() end
        end
    end
    function floor.act(i, action) return Game.action(floor, floor.players[i], floor.players, action) end
    return floor, unpack(floor.players)
end

-- Every dance can follow every other over at most three links, and the forms fit at each joint.
local function graph()
    for _, from in ipairs(Styles) do
        for _, to in ipairs(Styles) do
            for _, a in ipairs(from) do
                for _, b in ipairs(to) do
                    if not a.pole and not b.pole then
                        local form, route = a.form, Forms.route(a.form, b.form)
                        assert(#route <= 3 and (#route == 0) == (a.form == b.form), a.label .. " to " .. b.label)
                        for _, id in ipairs(route) do
                            assert(Emotes[id].once and Emotes[id].from == form)
                            form = Emotes[id].to
                        end
                        assert(form == b.form)
                    end
                end
            end
        end
        if not from.pole then
            assert(#from.accents >= 2)
            for _, id in ipairs(from.accents) do assert(Emotes[id].from == "any") end
        end
    end
    for _, link in ipairs(Styles.links) do assert(Emotes[link.id] == link and link.beats <= 4) end
end

-- Write down every move with the moment it begins. All of them lie on the beat of the world clock.
local function record(floor, player, seconds)
    local list, last, pace = {}, player.dance.id, player.dance.tempo
    floor.step(seconds, function()
        local dance = player.dance
        assert(player.state.emote == dance.id and player.state.wave > 0 and player.state.wave <= 2)
        if dance.id ~= last then
            local beat = dance.from * dance.tempo / 60
            assert(abs(beat - math.floor(beat + 0.5)) < 1e-6, Emotes[dance.id].label .. " begins off the beat")
            -- Another tempo starts with the closest beat of its own, at most half a beat away.
            local slack = dance.tempo == pace and 0 or 30 / dance.tempo
            assert(abs(floor.time - dance.from - dt / 2) < slack + dt, "A move begins in the middle")
            list[#list + 1], last, pace = dance.id, dance.id, dance.tempo
        end
    end)
    return list
end

local function same(list, ...)
    local expected = {...}
    assert(table.concat(list, " ") == table.concat(expected, " "), table.concat(list, " ") .. " instead of " .. table.concat(expected, " "))
end

-- A change waits for the cue and takes the links that lie in between.
local function change()
    local floor, p = open(31.27, {0, 0})
    assert(floor.act(1, "emote:19"))
    floor.step(0.3)
    assert(floor.act(1, "emote:20") and p.state.emote == 19, "The change did not wait for the beat")
    same(record(floor, p, 8), Forms.route(Emotes[19].form, Emotes[20].form)[1], 20)
    assert(not floor.act(1, "emote:20"))
    assert(floor.act(1, "emote:25"))
    same(record(floor, p, 10), 45, 46, 25)
    -- The last of several choices counts, and the first dance again takes a change back.
    assert(floor.act(1, "emote:24"))
    floor.step(0.2)
    assert(Acts.play(p, "emote:25", floor.time, floor.players))
    same(record(floor, p, 6))
    assert(Acts.play(p, "dance:accent", floor.time, floor.players) and not Acts.play(p, "dance:accent", floor.time, floor.players))
    same(record(floor, p, 8), Emotes[25].style.accents[1], 25)
    assert(not Acts.play(p, "emote:41", floor.time, floor.players), "A link is no dance of its own")
    assert(floor.act(1, "cancel") and not p.dance and p.state.wave == 0)
    assert(not Acts.play(p, "dance:accent", floor.time, floor.players))
end

-- The beat of the floor stays as long as the next dance fits it. Otherwise it changes to its own.
local function tempo()
    for _, a in ipairs(Styles) do
        for _, b in ipairs(Styles) do
            if a ~= b and not a.pole and not b.pole then
                local floor, p = open(12.1, {0, 0})
                assert(floor.act(1, "emote:" .. a[1].id))
                floor.step(0.2)
                assert(floor.act(1, "emote:" .. b[1].id))
                record(floor, p, 9)
                local fits = a.tempo >= b.range[1] and a.tempo <= b.range[2]
                assert(p.dance.id == b[1].id and p.dance.tempo == (fits and a.tempo or b.tempo), a.label .. " to " .. b.label)
                local back = assert(Game.state.decode(Game.state.encode(p.state)))
                assert((back.tempo or b.tempo) == p.dance.tempo)
            end
        end
    end
end

local function choreography()
    for _, sample in ipairs(Choreo.samples) do assert(Choreo.write(Choreo.read(sample.code)) == sample.code) end
    for _, bad in ipairs({"", "20", "20x0", "20x9", "20x1.", "41x1", "38x1", "12x1", "255x1", "020x1", "99999x1", ("20x1."):rep(16) .. "20x1", "20x1;x"}) do
        assert(not Choreo.read(bad), bad)
    end
    local floor, p = open(50.4, {0, 0})
    assert(not floor.act(1, "dance:perform:41x1") and not p.dance)
    assert(floor.act(1, "dance:perform:13x1.25x2.13x2") and p.state.emote == 13)
    local long = 60 / 126 * 64
    local seen = record(floor, p, long)
    for i, id in ipairs({46, 25, 47, 13, 46, 25}) do assert(seen[i] == id, table.concat(seen, " ")) end
    assert(floor.mail[1]:match("^dance %d+ 0 0 %d 13x1%.25x2%.13x2$"), floor.mail[1])
    -- An accent does not disturb the order, a single dance ends the choreography.
    while Emotes[p.dance.id].once do floor.step() end
    assert(floor.act(1, "dance:accent"))
    seen = record(floor, p, long)
    assert(seen[1] == 42 and p.dance.choreo and (" " .. table.concat(seen, " ") .. " "):find(" 46 25 47 13 46 ", 1, true))
    assert(floor.act(1, "emote:20"))
    floor.step(8)
    assert(p.dance.id == 20 and not p.dance.choreo and floor.mail[1] == "dance 0 0 0")
end

-- While somebody crosses the floor the dance goes on, the way is right and slow, and only running ends it.
local function travel()
    local floor, p = open(8, {0, 0, 0})
    assert(floor.act(1, "emote:22"))
    floor.moves[1] = {x = 1, z = 0}
    floor.step(3)
    assert(p.dance and p.x > 2 and p.x < 3.5 and abs(p.z) < 0.01 and abs(p.yaw + math.pi / 2) < 0.1)
    floor.moves[1] = nil
    floor.step(0.5)
    assert(p.dance and p.speed == 0)
    floor.moves[1] = {x = 0, z = 1, run = true}
    floor.step(0.1)
    assert(not p.dance and p.state.wave == 0)
    for bpm = 60, 180 do assert(Travel.pace(bpm) >= 0.7 and Travel.pace(bpm) <= 1.15) end
end

-- Dance up to somebody, face each other and circle around without losing the eyes of the other.
local function pair()
    local floor, a, b = open(20, {0, 0, 0}, {5, 0, 0}, {300, 0, 0})
    local function ask(i, action) return Acts.play(floor.players[i], action, floor.time, floor.players) end
    assert(not ask(1, "dance:with") and ask(1, "emote:22") and not ask(1, "dance:with:3") and not ask(1, "dance:with:1"))
    assert(ask(1, "dance:with:2"))
    floor.step(7)
    assert(a.dance and abs(Travel.distance(a, b) - Travel.close) < 0.06 and not a.dance.approach)
    assert(abs(a.yaw + math.pi / 2) < 0.2 and floor.mail[1] == "dance 0 2 0")
    floor.moves[1] = {x = 0, z = 1}
    floor.step(0.9)
    floor.moves[1] = nil
    floor.step(1)
    local gaze = math.atan2(a.x - b.x, a.z - b.z)
    assert(a.z > 0.5 and abs((a.yaw - gaze + math.pi) % (2 * math.pi) - math.pi) < 0.2, "The partner is out of sight")
    b.x = 200
    floor.step(0.1)
    assert(a.dance and not a.dance.partner and floor.mail[1] == "dance 0 0 0" and not ask(1, "dance:apart"))
end

-- Whoever joins shows the same step at every moment, through changes, tempos and accents. Nobody follows in a circle.
local function together()
    local floor, a, b, c = open(40.3, {0, 0}, {2, 0}, {0, 2})
    local function ask(i, action) return Acts.play(floor.players[i], action, floor.time, floor.players) end
    assert(not ask(2, "dance:join") and ask(1, "emote:24"))
    floor.step(1)
    assert(ask(2, "dance:join:1") and ask(3, "dance:join:2"))
    assert(c.dance.leader == a and not ask(1, "dance:join:2") and not ask(2, "dance:join:1"))
    local function alike()
        for _, other in ipairs({b, c}) do
            assert(other.state.emote == a.state.emote and other.state.tempo == a.state.tempo)
            assert(abs(other.state.wave - a.state.wave) < 0.05 or abs(abs(other.state.wave - a.state.wave) - 2) < 0.05)
        end
    end
    ask(1, "dance:perform:24x1.18x1.20x1")
    floor.step(25, alike)
    assert(floor.mail[2]:match("^dance 0 0 1$"), floor.mail[2])
    -- A choice of one's own, a new leader and the end of the one in front.
    assert(ask(2, "emote:13") and not b.dance.leader and ask(3, "dance:own") and not c.dance.leader)
    floor.step(10)
    assert(b.dance.id == 13 and c.dance)
    assert(ask(3, "dance:join:2") and ask(2, "dance:stop"))
    floor.step(2)
    assert(c.dance and not c.dance.leader and c.dance.id == 13, "The others stop with the first")
end

-- Another gesture takes the hands and keeps its whole length. A dance at another tempo leaves no trace in it.
local function interrupt()
    local floor, p = open(5, {0, 0})
    assert(Acts.play(p, "emote:24", 5) and Acts.play(p, "emote:22", 5))
    floor.step(5)
    p.state.tempo = 120
    assert(Acts.play(p, "emote:9", floor.time))
    floor.step(0.5)
    assert(not p.dance and p.state.emote == 9 and abs(p.state.wave - 1.5) < 0.02)
    assert(not Game.state.decode(Game.state.encode(p.state)).tempo)
    floor.step(2)
    assert(Acts.play(p, "emote:24", floor.time))
    Acts.door(p, {})
    assert(p.dance and not p.state.activity, "A door stopped the dance")
end

graph()
change()
tempo()
choreography()
travel()
pair()
together()
interrupt()
if ... then
    require("tests.dancing_keys")(open)
    require("tests.dancing_meanwhile")
end
print("PASS dancing | links, beat, tempo, choreographies, ways, partners, followers and keys")
