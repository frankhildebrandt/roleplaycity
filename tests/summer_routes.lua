local Lanes = require("games.linden.island.lanes")
local Game = require("games.linden")
local paths = {}

-- Point coordinates are local to the arrival, first along the coast, then towards the sea.
function paths.trau(walk)
    walk(0,13.55)
    walk(1.59,13.55)
    walk(1.59,15.46)
    walk(0,15.46)
end

local function booth(walk, x, depth)
    walk(x,1)
    walk(x,depth-1.82)
    walk(x-2.36,depth-1.82)
    walk(x-2.36,depth+1.86)
    walk(x,depth+1.86)
    walk(x,depth)
    walk(x,depth+1.86)
end

function paths.kino(walk)
    booth(walk,-4.94,3.3)
    walk(0,5.16)
    walk(0,16.86)
    walk(0,4.48)
    walk(3.9,4.48)
end

function paths.surf(walk)
    walk(-5.86,1)
    walk(-5.86,5.92)
    walk(5.86,5.92)
    walk(5.86,7)
    walk(1.95,6.52)
    walk(1.95,9.52)
    walk(-1,9.52)
end

function paths.segelbar(walk)
    walk(0,6.79)
    walk(9.15,6.79)
    walk(9.15,9.54)
    walk(-9.15,9.54)
    walk(-9.15,6.79)
end

function paths.putt(walk)
    booth(walk,-5.51,3.93)
    for i = -2, 2 do
        walk(i*4.06,7.66)
        walk(i*4.06,10.43)
        walk(i*4.06,7.66)
    end
end

local function move(world, player, x, z, name)
    world:move(player,x-player.x,z-player.z,Game.radius)
    assert(math.abs(player.x-x)+math.abs(player.z-z) < 0.001,
        ("%s blocked near %.2f / %.2f"):format(name,player.x,player.z))
end

-- Follow the entire trail through server collision, starting on an existing graded street.
local function trail(world, road)
    local p, first = Game.spawn(1,"Test"), road.points[1]
    assert(road.kind == "trail" and Lanes.nearest(first.x,first.z,true) < 0, road.name)
    p.x, p.z = first.x, first.z
    for _, point in ipairs(road.points) do move(world,p,point.x,point.z,road.name) end
end

return function(world, sites)
    local visited, length = {}, 0
    for _, site in ipairs(sites) do
        local gap, line, along = Lanes.nearest(site.x, site.z)
        assert(gap > 1.5 and gap < 6 and line, site.id)
        if not visited[line.road] then
            trail(world,line.road)
            visited[line.road], length = true, length+line.road.meters
        end
        local p = Game.spawn(1,"Test")
        p.x, p.z = line.x+along*line.tx, line.z+along*line.tz
        local function walk(u,v)
            local x,z = site.x+v, site.z+u
            move(world,p,x,z,site.name)
            assert(not world.grid:at(x,z).nature.clear(x,z,0.5), site.id .. " has vegetation")
            assert(select(2, world.terrain.sample(x,z)) == "sand", site.id)
        end
        walk(0,0)
        paths[site.id](walk)
    end
    return length
end
