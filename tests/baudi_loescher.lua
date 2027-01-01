package.path = "./?.lua;./?/init.lua;" .. package.path

local Game = require("games.linden")
local Motion = require("games.linden.doors.motion")
local world = require("engine.world").new(Game.layout)
Game.prepare(world)
Game.updateDoors(world, {}, 0, Game.radius)
local count = 0
local nearby = {}

-- Approach the cylinder on both sides of its centre, keeping the plaque out of the walking volume.
local function check(item)
    local function point(x, z, y)
        return {x = item.x+x*item.c+z*item.s, z = item.z-x*item.s+z*item.c, y = item.y+(y or 0)}
    end
    local label = ("Extinguisher at %.3f, %.3f"):format(item.x, item.z)
    for _, x in ipairs({-.09, 0, .09}) do
        local p = point(x, .84)
        assert(not world:blocked(p.x, p.z, Game.radius), label)
        for _ = 1, 80 do world:move(p, -.01*item.s, -.01*item.c, Game.radius) end
        local gap = (p.x-item.x)*item.s+(p.z-item.z)*item.c-Game.radius-.295
        assert(gap >= -.0001 and gap < .0101, label)
    end
    assert(world:trace(point(0, .8, .3), point(0, .1, .3)) < 1, label)
    assert(world:trace(point(0, .8, .7), point(0, .1, .7)) == 1, label)
    assert(world:trace(point(0, .8, 1.24), point(0, .1, 1.24)) == 1, label)
    for _, doors in ipairs({world.objects.entrances, world.objects.slidingDoors}) do
        for _, door in pairs(doors) do
            if (door.x-item.x)^2+(door.z-item.z)^2 < (door.w/2+2)^2 then nearby[door] = true end
        end
    end
end

-- Walk through the open leaf on its centreline and near each jamb in both directions.
local function cross(door)
    world.open[door.id] = true
    assert(Motion.advance(world, door))
    for _, side in ipairs({-1, 1}) do
        for _, lane in ipairs({.46-door.w/2, 0, door.w/2-.46}) do
            local x, z = door.x+door.cos*lane, door.z-door.sin*lane
            local dx, dz = door.sin*side*.78, door.cos*side*.78
            local p = {x = x-dx, z = z-dz}
            assert(not world:blocked(p.x, p.z, Game.radius), door.id)
            world:move(p, 2*dx, 2*dz, Game.radius)
            assert(math.abs(p.x-x-dx)+math.abs(p.z-z-dz) < .001, door.id)
        end
    end
end

for _, item in ipairs(world.objects.all) do
    if item.shape.id == "baudi_haus_loescher" then
        check(item)
        count = count+1
    end
end
assert(count == 11)
local doors = 0
for door in pairs(nearby) do
    cross(door)
    doors = doors+1
end
assert(doors == 3)
print(("PASS %d installed extinguishers, %d approaches, %d doorway crossings"):format(count, count*3, doors*6))
