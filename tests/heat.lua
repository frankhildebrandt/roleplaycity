-- The air shimmers above hot ground on sunny noons, behind running engines and above chimneys, and nowhere else.
local Heat = require("games.linden.environment.heat")
local Environment = require("games.linden.environment")
local Weather = require("games.linden.environment.weather")
local Shimmer = require("games.linden.scenery.heat")
local Sources = require("games.linden.scenery.heat.sources")
local models = require("games.linden.vehicles.catalog")

local function climate(hour, sky) return Environment.preview(hour, 12, Weather.types[sky]) end
local function noon(hour, sky) return Heat.noon(climate(hour, sky)) end
assert(noon(12, "sun") > 0.95 and noon(10.5, "sun") > 0.5, "No heat at noon")
for _, hour in ipairs({0, 7, 8, 17, 21}) do assert(noon(hour, "sun") == 0, "Heat at " .. hour) end
for _, sky in ipairs({"clouds", "rain", "fog", "storm"}) do assert(noon(12, sky) == 0, "Heat in weather " .. sky) end
assert(Heat.plume(climate(22, "sun")) == 1 and Heat.plume(climate(12, "rain")) == 0 and Heat.plume(climate(12, "storm")) == 0)

-- The town street is hot, the forest is not.
local told
local renderer = {heat = function(_, strength, ground, columns) told = {strength, ground, columns} end}
local function look(view)
    told = nil
    local world = {environment = view.climate or climate(12, "sun"), height = function() return 3 end,
                   vehicles = {list = view.cars or {}}}
    local eye = {x = view.x, y = 4.7, z = view.z}
    local shimmer = Shimmer.new()
    for i = 0, 180 do
        shimmer:update(renderer, world, view.tiles or {}, {x = view.x, z = view.z, state = view.state or {}},
                       {eye = eye, yaw = view.yaw or 0, inside = true}, i / 60)
    end
    return told
end
local street = look({x = -108, z = 80})
assert(street and street[1] > 0.9 and street[2] == 3 and #street[3] == 0, "The street stays cool")
assert(not look({x = -2894, z = -2680}), "The forest shimmers")
assert(not look({x = -108, z = 80, climate = climate(20, "sun")}), "The evening costs something")
assert(not look({x = -108, z = 80, state = {depth = 2}}), "The sea shimmers from below")

-- A running engine warms the air behind it. An electric or parked car does not, and speed blows it away.
local function car(changes)
    local values = {id = 1, kind = 1, x = -108, z = 72, y = 0, yaw = 0, speed = 0, energy = 1, damage = 0, driver = 9, spec = models[1]}
    for key, value in pairs(changes or {}) do values[key] = value end
    return values
end
local fleet = {list = {}, world = {height = function() return 0 end}}
local eye = {x = -108, y = 1.7, z = 78}
local function columns(cars, clear, chimneys)
    fleet.list = cars
    return Sources.near(chimneys or {}, fleet, eye, clear or 0, 1)
end
local idle = columns({car()})
assert(#idle == 8 and idle[3] > 72 and idle[5] > 0 and idle[8] == 1, "No hot air behind the exhaust")
assert(#columns({car({driver = false})}) == 0 and #columns({car({energy = 0})}) == 0 and #columns({car({speed = 12})}) == 0)
assert(#columns({car({z = 40})}) == 0, "Hot air shows too far away")
assert(#columns({car()}, 7) == 0, "Hot air covers the camera owner")
local fires = {}
for i = 1, 20 do fires[i] = {x = -108, y = 8, z = 78 - 2 * i} end
local crowd = columns({}, 0, fires)
assert(#crowd == 8 * Sources.limit and crowd[3] == 76 and crowd[11] == 74, "The nearest chimneys come first")
print("PASS heat")
