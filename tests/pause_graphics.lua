local Presets = require("games.linden.settings.presets")
local Options = require("games.linden.settings.options")
local Scenes = require("tests.render_scenes")
local Activities = require("games.linden.activities")
local Beds = require("games.linden.rest.beds")
local Riders = require("games.linden.vehicles.riders")
local directory = "build/pausenmenue/"
-- The street behind the figure is the picture of reference. The others show where the camera has less room or another task.
local street = {x = -108, z = 60, yaw = 0, pitch = 0.05, hour = 15, sky = "sun"}
local event, time = {}, 0
local Shots = {}

local function varied(changes)
    return setmetatable(changes, {__index = street})
end

local function listen(client)
    local session = client.session
    session.host, session.move = {flush = function() end}, function() end
    session.profile = {name = "Jonte Petersen", created = true}
    window.focused = function() return true end
    input.pressed = function(code) return code == event.key end
    input.down, input.repeated, input.clicked, input.mouse = function() return false end, function() return false end,
        function() return false end, function() return false end
    input.position, input.delta = function() return 0, 0 end, function() return 0, 0 end
    input.capture, input.captured = function() return true end, function() return false end
end

local function step(client, count, code, path)
    for i = 1, count do
        event, time = {key = i == 1 and code or nil}, time + 1 / 60
        client:control(1 / 60)
        client.actors:update(client.session.players, 1 / 60)
        client:render(time, i == count and path or nil)
    end
end

-- Start in the game, open the menu and come back. The pictures show the way at four moments in each direction.
local function drive(client, game, name, scene, prepare)
    Scenes.enter(client, game, scene)
    client.session.count = 24
    if prepare then prepare(client, client.session.players[1]) end
    client.pause.film = require("games.linden.pause.film").new()
    Scenes.settle(client)
    step(client, 60)
    step(client, 1, nil, directory .. name .. "-0-spiel.png")
    step(client, 14, key.escape, directory .. name .. "-1-anfang.png")
    step(client, 12, nil, directory .. name .. "-2-mitte.png")
    step(client, 84, nil, directory .. name .. "-3-menue.png")
    step(client, 20, key.escape, directory .. name .. "-4-zurueck.png")
    step(client, 80)
    assert(not client.pause:films() and not client.pause.page, name .. " must return to the game")
    print("PASS " .. name)
end

function Shots.tag(client, game) drive(client, game, "tag", street) end
function Shots.nacht(client, game) drive(client, game, "nacht", varied({hour = 22})) end
function Shots.regen(client, game) drive(client, game, "regen", varied({hour = 22, sky = "rain"})) end
function Shots.ego(client, game) drive(client, game, "ego", varied({first = true})) end

function Shots.zimmer(client, game)
    drive(client, game, "zimmer", varied({x = 1148.62, z = 12795.89, yaw = math.pi, hour = 20}))
end

-- With the back to the picture on the wall.
function Shots.wand(client, game)
    drive(client, game, "wand", varied({x = 1149.3, z = 12795.0, yaw = math.pi, hour = 20}))
end

function Shots.klein(client, game)
    window.resize(560, 420)
    drive(client, game, "klein", street)
    window.resize(1280, 800)
end

function Shots.breit(client, game)
    window.resize(1720, 720)
    drive(client, game, "breit", street)
    window.resize(1280, 800)
end

local function ride(client, me)
    local car = client.world.vehicles.list[1]
    car.speed = 0
    me.x, me.z, me.yaw = car.x, car.z, car.yaw
    Riders.board(car, me, 1)
end

function Shots.auto(client, game)
    local spot = {x = -109.6, z = 53, yaw = math.pi}
    for name, hour in pairs({auto = 15, autonacht = 22}) do
        drive(client, game, name, varied({x = spot.x, z = spot.z, car = spot, hour = hour}), ride)
        Riders.leave(client.world.vehicles.list[1], client.session.players[1])
    end
end

local function bench(world)
    for _, one in ipairs(world.objects.all) do
        if one.shape.id == "bank" then
            for _, seat in ipairs(world.grid:at(one.x, one.z).seats) do if seat.object == one then return seat end end
        end
    end
    error("No bench")
end

function Shots.sitzen(client, game)
    local seat = bench(client.world)
    drive(client, game, "sitzen", varied({x = seat.x, z = seat.z, yaw = -seat.yaw}), function(_, me) me.state.sitting = true end)
    client.session.players[1].state.sitting = nil
end

function Shots.liegen(client, game)
    local names = {krankenhaus_liege = "liege", motel_doppelbett = "bett"}
    for _, bed in ipairs(Beds.list(client.world)) do
        local id = bed.item.shape.id
        if names[id] then
            local x, z = bed:point(-bed.pillow, 0)
            drive(client, game, names[id], varied({x = x, z = z, yaw = -bed.yaw}), function(_, me) me.state.bed = bed.id end)
            names[id] = nil
        end
    end
    client.session.players[1].state.bed = nil
end

function Shots.schwimmen(client, game)
    local sea = {x = -1050, z = -6876, yaw = 0.6}
    for name, depth in pairs({schwimmen = 0, tauchen = 2}) do
        drive(client, game, name, varied(sea), function(_, me) me.state.depth, me.state.air = depth, 1 end)
    end
    client.session.players[1].state.depth = nil
end

function Shots.tanzen(client, game)
    drive(client, game, "tanzen", street, function(current, me)
        assert(Activities.play(me, "emote:20", current.world.environment.seconds or 0, current.session.players))
    end)
end

-- What lies on top of the menu, and the question before the end.
function Shots.darueber(client, game)
    Scenes.enter(client, game, street)
    client.session.count = 24
    Scenes.settle(client)
    step(client, 110, key.escape)
    step(client, 1, key.down)
    step(client, 60, key.enter, directory .. "darueber-einstellungen.png")
    step(client, 60, key.escape)
    step(client, 1, key.down)
    step(client, 5, key.enter, directory .. "darueber-karte.png")
    step(client, 5, key.escape)
    step(client, 1, key.down)
    step(client, 5, key.enter, directory .. "darueber-beenden.png")
    step(client, 2, key.escape)
    step(client, 90, key.escape)
    client.session.inbox.paused = clock.now() + 300
    step(client, 60, key.escape, directory .. "darueber-bewusstlos.png")
    client.session.inbox.paused = nil
    step(client, 60, key.escape)
    client.editor:prepare(client.session.players[1].state.look)
    client.editor.form = require("games.linden.editor.terms").new(client.editor)
    client.editor.active = true
    step(client, 60, key.escape, directory .. "darueber-einreise.png")
    step(client, 60, key.escape)
    client.editor.form, client.editor.active = nil, false
    print("PASS darueber")
end

-- Every frame of both ways, for a film of them, and the longest wait for one while the menu opens for the first time.
function Shots.film(client, game)
    Scenes.enter(client, game, varied({hour = 17.4}))
    client.session.count = 24
    Scenes.settle(client)
    local longest, number = 0, 0
    for _ = 1, 80 do
        local start = clock.now()
        step(client, 1, number == 0 and key.escape or nil)
        longest, number = math.max(longest, clock.now() - start), number + 1
    end
    print(("The longest frame took %.0f ms"):format(longest * 1000))
    step(client, 120, key.escape)
    for i = 0, 259 do
        local code = (i == 20 or i == 150) and key.escape or nil
        step(client, 1, code, ("%sfilm-%03d.png"):format(directory, i))
    end
end

-- check3d pause [name] [preset]
return function(client, game)
    assert(os.ensureDirectory(directory))
    window.limit(0)
    window.minimum(200, 150)
    window.resize(1280, 800)
    Scenes.start(client, game)
    listen(client)
    local values = Options.read()
    Presets.apply(values, tonumber(arg[4]) or 3)
    client.scene:configure(Options.graphics(values))
    for name, take in pairs(Shots) do
        if not arg[3] or name == arg[3] then take(client, game) end
    end
end
