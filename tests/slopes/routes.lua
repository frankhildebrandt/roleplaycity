-- Roads and paths on both islands keep a grade that carries, and the steepest of them still leads to the top.
local Game = require("games.linden")
local World = require("engine.world")
local Atlas = require("games.linden.island.atlas")
local sqrt = math.sqrt

local world = World.new(Game.layout)
Game.prepare(world, {}, Game.radius)

-- Visit both edges and the middle of every metre of a road.
local function trace(road, visit)
    for i = 2, #road.points do
        local a, b = road.points[i - 1], road.points[i]
        local dx, dz = b.x - a.x, b.z - a.z
        local length = sqrt(dx * dx + dz * dz)
        for along = 0, length do
            for side = -0.5, 0.5, 0.5 do
                local off = side * road.width / length
                visit(a.x + dx * along / length - dz * off, a.z + dz * along / length + dx * off)
            end
        end
    end
end

local summit
for _, road in ipairs(Atlas.roads) do
    if road.name == "Gipfelpfad" then summit = road end
    trace(road, function(x, z) assert(not world:incline(x, z), road.name .. " is too steep to walk") end)
end

local p = Game.spawn(1, "Mira")
p.x, p.z = summit.points[1].x, summit.points[1].z
for i = 2, #summit.points do
    local goal, reached = summit.points[i], false
    for _ = 1, 20000 do
        local dx, dz = goal.x - p.x, goal.z - p.z
        local distance = sqrt(dx * dx + dz * dz)
        reached = distance < 1
        if reached then break end
        Game.step(world, p, {x = dx / distance, z = dz / distance, run = true}, 1/30)
    end
    assert(reached, "the path to the summit is open")
end
