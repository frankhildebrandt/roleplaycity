-- One number tells how much snow lies: the same for everybody, without a jump, and none unless the server wants a winter.
local Environment = require("games.linden.environment")
local Winter = require("games.linden.environment.winter")
local defaults = require("games.linden.environment.config")
local Cells = require("games.linden.environment.cells")
local Snowy = require("games.linden.vehicles.snowy")
local day = 86400
local newYear = 1767225600    -- 1 January 2026

local function steady(winter, from, days, most)
    local last, least, highest
    for hour = 0, days * 24 do
        local depth = winter:read(0, from + hour * 3600)
        assert(depth >= 0 and depth <= 1 and (not last or math.abs(depth - last) < most), "The snow jumps")
        last, least, highest = depth, math.min(least or 1, depth), math.max(highest or 0, depth)
    end
    return least, highest
end

local function seasons()
    assert(select(2, steady(Winter.new("never"), newYear, 400, 0.001)) == 0)
    local least, highest = steady(Winter.new("always"), newYear, 400, 0.1)
    assert(least > 0.4 and highest > 0.95)
    local season = Winter.new("season")
    steady(season, newYear, 800, 0.1)
    assert(season:read(0, newYear) > 0.4 and season:read(0, newYear + 45 * day) > 0.4)
    assert(season:read(0, newYear + 62 * day) == 0 and season:read(0, newYear + 180 * day) == 0)
    assert(season:read(0, newYear + 340 * day) > 0.4, "December has no snow")
    assert(not pcall(Winter.new, "sometimes"))
end

-- Snow settles and melts in the time that was asked for, from whatever is there.
local function changing()
    local winter = Winter.new("never")
    winter:set("always", 100, 50, newYear)
    local full = winter:read(150, newYear)
    assert(winter:read(50, newYear) == 0 and math.abs(winter:read(100, newYear) - full / 2) < 1e-9)
    winter:set("never", 60, 100, newYear)
    assert(math.abs(winter:read(100, newYear) - full / 2) < 1e-9 and winter:read(160, newYear) == 0)
end

-- A player who joins later stands in the same snow.
local function synchronous()
    assert(defaults.winter == "never" and Environment.new():conditions().snow == 0)
    local server = Environment.new()
    server:setWinter("always", 0)
    local early = assert(Environment.decode(server:packet(), nil, 0))
    server.origin = server.origin - 600
    local packet = server:packet()
    local kept, late = assert(Environment.decode(packet, early, 600)), assert(Environment.decode(packet, nil, 3))
    assert(kept:at(601).snow == late:at(4).snow and late:at(4).snow > 0.4)
    assert(math.abs(kept:at(601).snow - server:conditions().snow) < 0.001)
end

-- It is too cold for thunder, and every cell keeps its place and strength.
local function silent()
    local fronts = Environment.new().fronts
    local count = 0
    for seconds = 5000, 40000, 500 do
        local warm, cold = fronts:read(seconds, 1), fronts:read(seconds, 1, true)
        for i, cell in ipairs(cold) do
            assert(Cells.kinds[cell.kind] ~= "storm" and cell.x == warm[i].x and cell.power == warm[i].power)
            count = count + (warm[i].kind ~= cell.kind and 1 or 0)
        end
    end
    assert(count > 0, "No thunderstorm to turn into snow")
end

-- A drive blows the snow off, and a parked vehicle is white again after a while.
local function vehicles()
    local world = {environment = {seconds = 0}, height = function() return 0 end, open = {}, grid = {at = function() end}}
    local car = {x = 0, z = 0, y = 0, driver = 1}
    assert(Snowy.bare(world, {x = 0, z = 0, y = 0}) == Snowy.least and Snowy.bare(world, car) == 1)
    car.driver = nil
    for _ = 1, 900 do
        world.environment.seconds = world.environment.seconds + 1
        Snowy.bare(world, car)
    end
    assert(car.bare.share < 0.05)
    car.driver = 1
    for _ = 1, 30 do
        world.environment.seconds = world.environment.seconds + 1
        Snowy.bare(world, car)
    end
    assert(car.bare.share == 1)
end

seasons()
changing()
synchronous()
silent()
vehicles()
