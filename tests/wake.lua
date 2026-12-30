-- Wheels throw up what lies below them, engines breathe visibly in cool air, and nothing rises from what stands still.
local Wake = require("games.linden.scenery.wake")
local Kinds = require("games.linden.scenery.wake.kinds")
local Terrain = require("games.linden.island.terrain")
local models = require("games.linden.vehicles.catalog")
local clear, rain, fog = {0.17, 0, 0.035, 0, 0}, {1, 1, 0.44, 1, 0}, {0.72, 0, 1, 0.3, 0}
local made
local renderer = {puff = function(_, puff) made[#made + 1] = puff end}
local world = {height = function(_, x, z) return Terrain.height(x, z) end, grid = {at = function() end}}

local function drive(view)
    made = {}
    local wake = Wake.new()
    local car = {id = 1, kind = view.kind or 1, x = view.x or -108, z = view.z or 60, y = 0, yaw = 0, speed = view.speed,
                 steer = 0, wheel = 0, energy = view.energy or 1, damage = view.damage or 0, driver = not view.parked and 9 or nil,
                 spec = models[view.kind or 1]}
    world.vehicles = {list = {car}, world = world}
    world.environment = {weather = view.weather or clear, sun = {0, view.sun or 0.8, 0}, lamps = view.lamps or 0}
    for i = 0, 60 do
        car.z = car.z - car.speed / 60
        car.y = Terrain.height(car.x, car.z)
        wake:update(renderer, world, {}, {}, view.eye or car, i / 60)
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

-- Clouds stay behind the axle on both sides and follow the car a little.
local left, right = fast[1], fast[2]
assert(left.x < -108 and right.x > -108 and left.dz < -3 and left.y < Terrain.height(-108, 60) + 0.6)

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
