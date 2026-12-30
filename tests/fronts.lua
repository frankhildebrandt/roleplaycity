-- Showers cross the islands: the same for everybody, without a jump, and in every region often enough.
local Environment = require("games.linden.environment")
local Cells = require("games.linden.environment.cells")
local Fronts = require("games.linden.environment.fronts")
local Lightning = require("games.linden.environment.lightning")
local View = require("games.linden.environment.view")
local Air = require("games.linden.vehicles.air")
local rule = require("games.linden.environment.config").fronts

local function climate(fronts, seconds)
    local base = {0.17, 0, 0.035, 0, 0}
    return {seconds = seconds, weather = base, base = base, cells = fronts:read(seconds, 1)}
end

-- The first showers differ after every start of a server. The tests need the same ones each time.
local function predictable(options)
    local server = Environment.new(options)
    server.fronts = Fronts.new(rule, 1767000000)
    return server
end

-- A player who joins later computes the same weather as the server and everybody else.
local function synchronous()
    local server = predictable()
    server.origin = server.origin - 5000
    local early = assert(Environment.decode(server:packet(), nil, 10))
    server.origin = server.origin - 30
    local packet = server:packet()
    assert(#packet < 700, #packet .. " bytes")
    local kept, late = assert(Environment.decode(packet, early, 40)), assert(Environment.decode(packet, nil, 40))
    local truth, wet = server:conditions(), 0
    truth.seconds = kept.seconds + 1
    for x = -4000, 4000, 500 do
        for z = -7000, 13000, 500 do
            local place = {x = x, z = z}
            local one, two, three = kept:at(41, place).weather, late:at(41, place).weather, Cells.at(truth, x, z)
            for i = 1, 5 do
                assert(one[i] == two[i], "Two clients see different weather")
                assert(math.abs(one[i] - three[i]) < 0.001, "Client and server disagree")
            end
            wet = wet + (one[2] > 0.3 and 1 or 0)
        end
    end
    assert(wet > 0, "No shower at all")
end

-- Follow somebody who stands, or drives to and fro at this speed, through four hours of weather.
local function continuous(fronts, speed)
    local last
    for tick = 0, 4 * 36000 do
        local way = speed * tick / 10 % 6000
        local weather = Cells.at(climate(fronts, tick / 10), way < 3000 and way or 6000 - way, 200)
        for i = 1, 5 do
            assert(weather[i] >= 0 and weather[i] <= 1)
            assert(not last or math.abs(weather[i] - last[i]) < 0.008 + 0.0016 * speed,
                   ("Value %d jumps by %.3f"):format(i, last and weather[i] - last[i] or 0))
        end
        last = weather
    end
end

-- Count the time with rain, thunder and fog in every region and the showers that begin there.
local function census(fronts, hours)
    local found = {}
    for _, region in ipairs(rule.regions) do found[region.name] = {rain = 0, thunder = 0, fog = 0, showers = 0} end
    for tick = 1, hours * 360 do
        local now = climate(fronts, tick * 10)
        for _, region in ipairs(rule.regions) do
            local sum, weather = found[region.name], Cells.at(now, region.x, region.z)
            local raining = weather[2] > 0.25
            sum.showers = sum.showers + (raining and not sum.raining and 1 / hours or 0)
            sum.raining = raining
            for i, name in pairs({[2] = "rain", [3] = "fog", [5] = "thunder"}) do
                sum[name] = sum[name] + (weather[i] > (i == 3 and 0.55 or 0.25) and 1 / hours / 360 or 0)
            end
        end
    end
    return found
end

local function changeable(fronts)
    local found = census(fronts, 60)
    for name, sum in pairs(found) do
        print(("%s: rain %.0f%%, thunder %.0f%%, fog %.0f%%, %.1f showers an hour"):format(
            name, 100 * sum.rain, 100 * sum.thunder, 100 * sum.fog, sum.showers))
        assert(sum.rain > 0.05 and sum.rain < 0.35 and sum.showers > 1 and sum.showers < 7, name)
        assert(sum.thunder > 0.005 and sum.thunder < 0.12, name)
    end
    assert(found.Tannenpass.fog > 2 * found.Oststrand.fog and found.Nordkap.thunder > found.Oststrand.thunder)
end

-- The street stays wet behind a shower and dries while the sky is already clear. Nothing is wet ahead of it.
local function trail()
    local cell = {kind = 1, born = 0, stop = 600, x = 0, z = 0, vx = 10, vz = 0, radius = 500, power = 1}
    local function at(x, seconds)
        local base = {0, 0, 0, 0, 0}
        return Cells.at({seconds = seconds, weather = base, base = base, cells = {cell}}, x, 0)
    end
    assert(at(3000, 300)[2] == 1 and at(3000, 300)[4] == 1)
    assert(at(3900, 300)[1] == 0 and at(3900, 300)[4] == 0)
    assert(at(3700, 300)[1] > 0.1 and at(3700, 300)[2] == 0, "No clouds announce the shower")
    local behind = at(2000, 300)
    assert(behind[1] == 0 and behind[2] == 0 and behind[4] > 0.5 and behind[4] < 0.9, "The trail is dry")
    assert(at(0, 300)[4] == 0 and at(6000, 600)[4] == 1 and at(6000, 600)[2] == 0)
    assert(at(6000, 720)[4] == 0.5 and at(6000, 840)[4] == 0)
end

-- Lightning strikes inside the thunderstorm, and people far away see the same strike in a weaker light.
local function thunderstorm()
    local cell = {kind = 2, born = 0, stop = 600, x = 0, z = 0, vx = 10, vz = 0, radius = 500, power = 1}
    local base, count = {0.17, 0, 0.035, 0, 0}, 0
    local now = {seconds = 0, weather = base, base = base, cells = {cell}}
    for seconds = 0, 600, 0.05 do
        now.seconds = seconds
        local x, z, near = Lightning.at(now, 10 * seconds, 0)
        local farX, farZ, far = Lightning.at(now, 10 * seconds, 6000)
        assert(x == farX and z == farZ and far <= near)
        assert(near == 0 or (x - 10 * seconds)^2 + z^2 < 400^2)
        count = count + (near > 0.4 and 1 or 0)
    end
    assert(count > 100, "The thunderstorm is dark")
    local claps = 0
    Lightning.thunder(now, 0, 700, 3000, 2000, function() claps = claps + 1 end)
    assert(claps >= 98 and claps <= 101, claps .. " claps")
end

-- A chosen weather takes over everywhere, and the cells come back with "auto".
local function override()
    local server = predictable()
    server.origin = server.origin - 5000
    server:setWeather("rain", 0)
    assert(#server:conditions().cells == 0)
    server:setWeather("auto", 0)
    assert(#server:conditions().cells > 3)
    assert(not Environment.decode(server:packet() .. " 4 0 600 0 0 1 0 500 1", nil, 1), "Unknown kind of cell")
end

-- The rainbow follows from the same numbers, so everybody at a place sees it at the same time. No hour of a day and no
-- passing shower lets it jump.
local function rainbow()
    local server = predictable({time = {mode = "cycle", startHour = 6, startMinute = 0, dayMinutes = 120},
                                weather = {fadeSeconds = 45, sequence = {{"sun", 420}, {"clouds", 180}}}, fronts = rule})
    local early = assert(Environment.decode(server:packet(), nil, 0))
    local here, shown, last = {x = 0, z = 0}, 0, nil
    for seconds = 0, 7200, 60 do
        server.origin = server.origin - 60
        local packet = server:packet()
        early = assert(Environment.decode(packet, early, seconds))
        local late = assert(Environment.decode(packet, nil, 3))
        for i = 0, 59 do
            local one, two = View.rainbow(early:at(seconds + 1 + i, here)), View.rainbow(late:at(4 + i, here))
            assert(math.abs(one - two) < 1e-6, "Two clients see different rainbows")
            assert(not last or i == 0 or math.abs(one - last) < 0.1, "The rainbow jumps")
            shown, last = shown + one, one
        end
    end
    print(("fronts sun for a rainbow %.0f %% of a day"):format(100 * shown / 7260))
    assert(shown > 700, "The sun is never right for a rainbow")
end

-- A car in a shower feels more wind than one in the sun, at the same moment.
local function localWind()
    local base = {0.17, 0, 0.035, 0, 0}
    local storm = {kind = 2, born = 0, stop = 600, x = 0, z = 0, vx = 0.01, vz = 0, radius = 500, power = 1}
    local now = {seconds = 300, weather = base, base = base, cells = {storm}}
    local spec, wave = {height = 1.4, halfLength = 2}, 2 * math.pi / 0.044
    local function drag(x)
        return math.abs(Air.forces({x = x, z = 0, yaw = math.pi / 2, speed = 0, kind = 1, spec = spec}, now))
    end
    assert(drag(0) > 3 * drag(20 * wave))
end

synchronous()
trail()
thunderstorm()
override()
rainbow()
localWind()
changeable(Fronts.new(rule, 1767000000))
continuous(Fronts.new(rule, 1767000000), 0)
continuous(Fronts.new(rule, 1767000001), 50)
