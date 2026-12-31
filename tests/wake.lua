-- Wheels throw up what lies below them, engines breathe visibly in cool air, and nothing rises from what stands still.
local Wake = require("games.linden.scenery.wake")
local Kinds = require("games.linden.scenery.wake.kinds")
local Cells = require("games.linden.environment.cells")
local Terrain = require("games.linden.island.terrain")
local models = require("games.linden.vehicles.catalog")
local clear, rain, fog = {0.17, 0, 0.035, 0, 0}, {1, 1, 0.44, 1, 0}, {0.72, 0, 1, 0.3, 0}
local world = {height = function(_, x, z) return Terrain.height(x, z) end, grid = {at = function() end}}

-- Drive straight for a second. The test road is level, so the tyres touch it at axle Z and road height.
local function drive(view)
    local made, renderer = {}, {}
    local wake = Wake.new()
    local car = {id = 1, kind = view.kind or 1, x = view.x or -108, z = view.z or 60, y = 0, yaw = 0, speed = view.speed,
                 steer = 0, wheel = 0, energy = view.energy or 1, damage = view.damage or 0, driver = not view.parked and 9 or nil,
                 spec = models[view.kind or 1]}
    function renderer:puff(puff)
        if puff.puddle == 1 then
            local axle = car.z + (car.speed < 0 and -car.spec.axle or car.spec.axle)
            assert(math.abs(puff.z - axle) < 0.001 and math.abs(puff.y - car.y) < 0.001, "Spray misses the contact patch")
        end
        made[#made + 1] = puff
    end
    world.vehicles = {list = {car}, world = world}
    world.environment = view.climate or {weather = view.weather or clear, sun = {0, view.sun or 0.8, 0}, lamps = view.lamps or 0}
    for i = 0, 60 do
        car.z = car.z - car.speed / 60
        car.y = Terrain.height(car.x, car.z)
        wake:update(renderer, world, {}, {}, view.eye or car, i / 60, view.fronts)
    end
    return made
end

local function mean(puffs, field)
    local sum = 0
    for _, puff in ipairs(puffs) do sum = sum + puff[field] end
    return sum / math.max(1, #puffs)
end

-- Spray grows with speed and has gone at a standstill.
local slow, fast = drive({speed = 6, weather = rain}), drive({speed = 20, weather = rain})
assert(#slow > 4 and #fast > #slow and mean(fast, "cover") > 2 * mean(slow, "cover"), "Speed does not raise the spray")
assert(fast[1].color == Kinds.spray.color and fast[1].puddle == 1)
assert(#drive({speed = 0, weather = rain, parked = true}) == 0 and #drive({speed = 20}) == 0, "A dry road sprays")

-- Spray follows the car a little, even in reverse.
local left, right = fast[1], fast[2]
assert(left.x < -108 and right.x > -108 and left.dz < -3 and drive({speed = -20, weather = rain})[1].dz > 3)
assert(#drive({speed = 20, climate = {weather = rain, snow = 0.1}}) == 0, "Snowfall raises spray")
local snow = drive({speed = 20, climate = {weather = rain, snow = 0.6}})
assert(#snow > 0 and snow[1].color == Kinds.snow.color and snow[1].puddle == 0, "Wheels no longer lift loose snow")

-- Drive along the edge of a shower. The viewer can be on either side of the road.
local function crossing(distance, offset, fronts, idle)
    local eye = {x = -108 + offset, z = 50}
    local cell = {kind = 1, born = 0, stop = idle and 180 or 600, z = 50, vx = 5, vz = 0, radius = 600, power = 1}
    cell.x = -108 - distance - cell.vx * 180
    local climate = {seconds = 180 + (idle or 0), base = clear, cells = {cell}}
    climate.weather = Cells.at(climate, eye.x, eye.z)
    return drive({speed = 20, eye = eye, climate = climate, fronts = fronts})
end

assert(#crossing(535, -69, true) == 0, "A wet viewer makes a dry road spray")
assert(#crossing(466, 69, true) == #fast, "A dry viewer stops spray on a wet road")
assert(#crossing(466, 69, false) == 0, "Spray ignores the uniform weather setting")
assert(#crossing(535, -69, false) == #fast, "Uniform rain misses the road")
local edge = crossing(503.5, 69, true)
assert(#edge == #fast / 2 and edge[1].x < -108, "The two wheels miss the edge of the shower")
assert(#crossing(-800, 0, true, 30) == #fast, "The road dries before the shower's trail has passed")
assert(#crossing(0, 0, true, Cells.drying) == 0, "Spray outlasts the wet road")

-- Dust needs loose, dry ground.
local dust = drive({x = 3285, z = -2070, speed = 9})
assert(#dust > 8 and dust[1].color == Kinds.sand.color and dust[1].puddle == 0)
assert(#drive({x = 3285, z = -2070, speed = 9, weather = rain}) == 0, "Wet sand raises dust")

-- Combustion engines idle visibly in cool or damp air. The others have nothing to show.
local function idle(view)
    view.speed = 0
    return #drive(view)
end
assert(idle({}) == 0, "Fumes at noon")
assert(idle({sun = -0.3}) > 5 and idle({weather = fog}) > 5, "No fumes in cool air")
assert(idle({sun = -0.3, energy = 0}) == 0 and idle({sun = -0.3, damage = 1}) == 0 and idle({sun = -0.3, parked = true}) == 0)
for kind, spec in ipairs(require("games.linden.vehicles.power.profiles")) do
    local burns = spec.kind == "petrol" or spec.kind == "diesel"
    assert((idle({sun = -0.3, kind = kind}) > 0) == burns, "Wrong fumes behind vehicle " .. kind)
end

-- Tail lamps colour what arises beside them, distant cars cost nothing, and a crowded road stays within the buffer.
assert(drive({speed = 14, weather = rain, lamps = 1})[1].glow and not fast[1].glow)
assert(#drive({speed = 14, weather = rain, eye = {x = 100, z = 60}}) == 0)
assert(10 * #drive({speed = 40, weather = rain}) * Kinds.spray.life < 1024, "Ten cars overflow the list")
print("PASS wake")
