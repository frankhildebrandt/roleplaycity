-- check3d konsum-kosten [rounds]. What thirty people cost who eat, drink and smoke within sight of each other, against the
-- same thirty with empty hands and with the article only carried. The kinds take turns, so that other work on the computer
-- meets all of them alike.
local Consume = require("games.linden.consume")
local Fixture = require("tests.economy.fixture")
local Kit = require("tests.luggage")
local Options = require("games.linden.settings.options")
local Presets = require("games.linden.settings.presets")
local Protocol = require("engine.protocol")
local Scenes = require("tests.render_scenes")
local Snapshots = require("engine.snapshots")
local film = require("tests.film")
local kinds = require("games.linden.consume.kinds")
local people, rounds = 30, tonumber(arg[3] or 8)
local menu = {"water", "burger", "smokecrown", "coffee", "moewenrot", "stew", "pastry", "haze", "fries", "beer"}

local function median(values)
    table.sort(values)
    local middle = #values / 2
    return (values[math.ceil(middle)] + values[math.floor(middle) + 1]) / 2
end

local function show(name, values, unit, digits)
    print(("%-34s %8." .. digits .. "f %s"):format(name, median(values), unit))
end

local function guest(f, id)
    local p = f:join(id, "Gast" .. string.char(97 + math.floor(id / 26), 97 + id % 26))
    p.x, p.z = -108 + (id - 1) % 6 * 1.2, 80 + math.floor((id - 1) / 6) * 1.2
    f.sim.interest:update(p)
    return p
end

-- Everybody starts again at once, with a full pocket and no lasting effect.
local function serve(p)
    local id, e = menu[p.id % #menu + 1], p.economy
    e.hunger, e.thirst, e.effect, e.remaining = 3000, 3000, nil, 0
    e.pocket = Kit.fill("pocket", {[id] = 1})
    for slot, thing in pairs(e.pocket.slots) do
        if thing.id == id then assert(Consume.begin(p, id, e.pocket, slot, true) == "started") end
    end
end

-- Ten seconds of the server with one observer per person. Returns milliseconds, bytes and changed rows per snapshot.
local function serverRound(f, eating)
    local sim, encoders, known = f.sim, {}, {}
    for id in pairs(sim.players) do encoders[id] = Snapshots.new() end
    local spent, bytes, changed, count = 0, 0, 0, 0
    for step = 1, 660 do
        local start = clock.now()
        sim:step()
        if sim.tick % Protocol.interval == 0 then
            local rows, size = Protocol.rows(sim), 0
            for id, p in pairs(sim.players) do
                encoders[id]:encode(sim, p, rows, function(data) size = size + #data end)
                encoders[id]:ack(sim.tick)
            end
            if step > 60 then bytes, count = bytes + size / people, count + 1 end
        end
        if step > 60 then spent = spent + clock.now() - start end
        if sim.tick % Protocol.interval == 0 then
            for id, p in pairs(sim.players) do
                local state = p.state.consume and p.state.consume .. p.state.consumeAge or ""
                if step > 60 and known[id] ~= state then changed = changed + 1 end
                known[id] = state
            end
        end
        if eating then
            for _, p in pairs(sim.players) do if not p.meal then serve(p) end end
        end
    end
    for _, p in pairs(sim.players) do Consume.stop(f.sim.service, p) end
    return spent * 1000 / 600, bytes / count, changed / count
end

local function server()
    local f, results = Fixture.new(), {}
    for id = 1, people do guest(f, id) end
    for round = 0, 2 * rounds - 1 do
        local eating = round % 2 == 1
        local found = results[eating] or {{}, {}, {}}
        results[eating] = found
        for i, value in ipairs({serverRound(f, eating)}) do found[i][#found[i] + 1] = value end
    end
    for _, eating in ipairs({false, true}) do
        local name = eating and "Server, 30 essen" or "Server, 30 mit leeren Händen"
        show(name, results[eating][1], "ms je Schritt", 4)
        show(name, results[eating][2], "Byte je Bild und Person", 1)
        show(name, results[eating][3], "geänderte Zeilen je Bild", 2)
    end
end

-- Dress a player for one of the three kinds at a moment in seconds.
local function pose(p, kind, time)
    local id = menu[p.id % #menu + 1]
    local meal = kinds(id)
    p.state.consume, p.state.consumeAge, p.state.gear = nil, nil, {}
    if kind == "hand" then p.state.gear = {right = id} end
    if kind == "meal" then p.state.consume, p.state.consumeAge = id, math.floor((time + p.id * 1.7) % meal.seconds) end
end

local function client(view, game)
    Scenes.resize(1600, 1000)
    Scenes.start(view, game)
    local values = Options.read()
    Presets.apply(values, 4)
    view.scene:configure(film(values))
    for _, item in ipairs(Scenes.list) do
        if item.name == "kai-mittag" then
            Scenes.enter(view, game, setmetatable({guests = people, crowd = true}, {__index = item}))
        end
    end
    Scenes.settle(view)
    window.limit(0)
    local climate, samples, time = view.world.environment, {empty = {}, hand = {}, meal = {}}, 0
    local order = {"empty", "hand", "meal", "meal", "hand", "empty"}
    for round = 1, rounds do
        for _, kind in ipairs(order) do
            local frames = {}
            for i = 1, 150 do
                time, climate.seconds = time + 1 / 60, climate.seconds + 1 / 60
                for id, p in pairs(view.session.players) do
                    if id > 1 then pose(p, kind, time) end
                end
                local start = clock.now()
                view.actors:update(view.session.players, 1 / 60)
                view:render(time)
                assert(window.syncGPU())
                if i > 60 then frames[#frames + 1] = (clock.now() - start) * 1000 end
            end
            if round > 1 then table.insert(samples[kind], median(frames)) end
        end
    end
    show("Client, 30 mit leeren Händen", samples.empty, "ms je Bild", 2)
    show("Client, 30 tragen es", samples.hand, "ms je Bild", 2)
    show("Client, 30 essen", samples.meal, "ms je Bild", 2)
end

return function(view, game)
    server()
    client(view, game)
    print("PASS konsum-kosten")
end
