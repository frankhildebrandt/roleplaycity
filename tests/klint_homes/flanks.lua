-- The walls beside a stair hold from the first to the last tread, even where the treads reach the next storey.
local Game = require("games.linden")
local Levels = require("games.linden.levels")
local Stock = require("games.linden.klint.homes.stock")
local Walls = require("games.linden.klint.homes.walls")
local World = require("engine.world")
local world = World.new(Game.layout)
local walls = 0

-- Both faces of a stair that end at a wall, as the line of that wall.
local function flanks(plan, space)
    local list = {}
    for _, e in ipairs(plan.walls) do
        if e.kind=="wall" and e.upright and (e.a==space or e.b==space) then list[#list+1] = e end
    end
    return list
end

local function free(b, plan, e, along)
    for _, d in ipairs(plan.doors) do
        if Walls.holds(e, d) and math.abs((d.at or d.z)-along)<d.width/2+Game.radius then return true end
    end
    local x, z = b:point(e.at+(e.near+e.far)/2, along)
    return Levels.view(world, plan.level):blocked(x, z, Game.radius)
end

for _, b in ipairs(Stock.all()) do
    for level = 0, b.top do
        local plan = b.plans[level]
        for _, space in ipairs(plan.spaces) do
            for _, e in ipairs(space.kind=="stair" and flanks(plan, space) or {}) do
                walls = walls+1
                for along = e.from+0.02, e.to-0.02, 0.06 do
                    assert(free(b, plan, e, along), ("Open wall beside the stair in %s, storey %d"):format(b.id, level))
                end
            end
        end
    end
end
assert(walls>100)
print(("Klint housing · %d walls beside stairs hold"):format(walls))
