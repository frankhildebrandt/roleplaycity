local Game = require("games.linden")
local Airfield = require("games.linden.klint.airport.airfield")
local Alleys = require("games.linden.island.alleys")
local Plan = require("games.linden.island.alleys.plan")
local Stations = require("games.linden.island.stations")
local doors = require("games.linden.island.alleys.doors")
local walk = require("tests.alley_walk")
local world = require("engine.world").new(Game.layout)
world.vehicles = require("games.linden.vehicles").new(world)
local path = walk(world, Game.radius)
local seen, front, rear, playable = {}, 0, 0, 0

-- A bush can reach across two patch boundaries. At corners use its actual radius.
local seam = Plan.new()
seam:add("path", 24.2, -26, 26, -24.2)
assert(seam:near(24.2,-26) and not seam:near(24,-25))
assert(seam:near(23.8,-25,0.401) and not seam:near(23.8,-25,0.399))
assert(seam:near(23.8,-23.9,0.501) and not seam:near(23.8,-23.9,0.499))

for _, site in ipairs(Stations.list) do
    assert(not Alleys.near(site.x, site.z, 25), "Walk on a reserved site: " .. site.id)
end

local function check(x, z, dx, dz, offset)
    local ok, reason = path(x+dx*offset, z+dz*offset)
    if not ok then error(("Door %.2f / %.2f: %s"):format(x,z,reason)) end
end

-- Walk from the outside edge of each solid shell. The landing reaches underneath the overhang.
doors(function(d)
    if d.rear then rear = rear + 1 else front = front + 1 end
    seen[d.building] = (seen[d.building] or 0) + 1
    local x, z = d.x-d.dx*d.inset, d.z-d.dz*d.inset
    assert(Alleys.near(x,z,0.0001) and Alleys.near(d.x,d.z))
    local wall = world:height(x,z)
    if math.abs(wall-d.building.y) >= 0.1 then
        error(("Threshold out of level at %.2f / %.2f"):format(d.x,d.z))
    end
    check(d.x, d.z, d.dx, d.dz, 0.49)
end)
local counts = {block = 2, crane = 0, lookout = 0, depot = 3, hall = 5, captain = 2, frontage = 2, terrace = 2}
for _, b in ipairs(require("games.linden.island.buildings")) do
    assert((seen[b] or 0) == (counts[b.kind] or 1), b.kind .. " entrance count")
end
-- The former blocks on Kanalweg and at the corner of Marktgasse now have interactive shop entrances.
assert(front >= 878 and rear >= 737)

-- Load both rows of quay shops before enumerating the actual entrance registry.
for _, x in ipairs({-48, 0, 48}) do world.grid:at(x,0) end
local stalls = {}
path = walk(world, Game.radius, true)
for _, door in pairs(world.objects.entrances) do
    if Airfield.contains(door.x, door.z) then
        -- Secure thresholds have a clear landing on both sides, but no public path to the street.
        for side = -1, 1, 2 do
            assert(not world:blocked(door.x + side*door.sin, door.z + side*door.cos, Game.radius))
        end
    elseif door.interior or (door.floor or 0) > 0 then
        -- Interior and balcony thresholds lead onto their own floor, not onto a public street.
        local view = require("games.linden.levels").view(world,door.floor)
        for side = -1, 1, 2 do
            assert(not view:blocked(door.x+side*0.52*door.sin,door.z+side*0.52*door.cos,Game.radius))
        end
    elseif door.cubicle then
        stalls[#stalls + 1] = door
    else
        check(door.x, door.z, door.sin, door.cos, 0.52)
        playable = playable + 1
    end
end
-- Room doors are indexed by floor. The motel walk test continues upstairs from both landings.
assert(playable >= 51 and #world.objects.motelDoors == 20)
local rooms = 0
for _, door in ipairs(world.objects.motelDoors) do
    if door.floor == 0 then
        check(door.x, door.z, door.sin, door.cos, 0.52)
        rooms = rooms + 1
    end
end
assert(rooms == 10)
playable = playable + rooms
for _, x in ipairs({3120.3125, 3133.4375}) do
    assert(Alleys.near(x,-2113.32))
    check(x,-2113.32, 0,1, 0.55)
end
print(("Walked %d frontages and gates, %d rear doors, %d interactive doors"):format(front, rear, playable))

-- A second exit in the same courtyard must not hide an obstructed branch or a parked car.
local function centre(p)
    local x, z = (p.x1+p.x2)/2, (p.z1+p.z2)/2
    local w, d = p.x2-p.x1, p.z2-p.z1
    local length, clearance = math.max(w,d), 0.46
    local steps = math.ceil(length/0.25)
    for i = 0, steps do
        local shift = math.max(0, length-2*clearance)*(i/steps-0.5)
        local u, v = x + (w > d and shift or 0), z + (w > d and 0 or shift)
        local nature = world.grid:at(u,v).nature
        if world:blocked(u,v,Game.radius) or world.vehicles:blocked(u,v,Game.radius)
            or nature and nature.clear(u,v,Game.radius) then
            error(("Obstructed or unreserved walk at %.2f / %.2f"):format(u,v))
        end
    end
    return steps+1
end

local checked, samples = {}, 0
for key, list in pairs(Alleys.tiles) do
    if type(key) == "number" then
        for _, p in ipairs(list) do
            if p.kind ~= "step" and not checked[p] then
                checked[p] = true
                samples = samples + centre(p)
            end
        end
    end
end
print(("Checked %d walkway centres with the parked fleet"):format(samples))
require("tests.alley_steps")
require("tests.alley_mesh")

-- From an interior stall the route uses the washroom slider and the street entrance.
local diner = require("games.linden.island.atlas").targets.klintmorrow.origin
local function openAt(x, z)
    local visitor = {x = diner.x + x, z = diner.z + z, state = {floor = 0}}
    local door = assert(world:nearDoor(visitor, 0.4))
    world.open[door.id] = true
end
openAt(0, 0.16)
local morrow = require("games.linden.klint.houses.morrow")
for _, room in ipairs(morrow.rooms) do
    if room[3] == "WC" then openAt(room.entry, morrow.doors) end
end
Game.updateDoors(world, {}, 0.8, Game.radius)
path = walk(world, Game.radius, true)
assert(#stalls == 5)
for _, door in ipairs(stalls) do
    check(door.x, door.z, door.sin, door.cos, 0.52)
end
