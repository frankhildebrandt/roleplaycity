local Game = require("games.linden")
local doors = require("games.linden.island.alleys.doors")
local junctions = require("tests.gardens.junctions")
local Collision = require("engine.world.collision")
local targets = require("games.linden.island.atlas").targets
local motel = require("games.linden.vehicles.parking")[8]
local abs = math.abs

-- Test the full door axis, including rear entrances and gates that have no player action.
local function entrances(world)
    local list = {}
    doors(function(door)
        local x, z = door.x+1.6*door.dx, door.z+1.6*door.dz
        local w, d = door.dx == 0 and 0.77 or 1.6, door.dx == 0 and 1.6 or 0.77
        world:solids(x-w, z-d, x+w, z+d, function(box)
            if box.garden and abs(box.x-x) < w+box.w/2 and abs(box.z-z) < d+box.d/2 then
                error(("Blocked entrance at %g, %g by %s"):format(door.x,door.z,box.garden.kind))
            end
        end)
        list[#list+1] = door
    end)
    return list
end

local function destination(gate, list)
    if gate.wing > 2 then return -gate.wing-0.46 end
    for _, door in ipairs(list) do
        if gate.s == door.dx and gate.c == door.dz and not door.rear then
            local x, z = gate.x-door.x, gate.z-door.z
            local depth = x*gate.s + z*gate.c
            if abs(x*gate.c-z*gate.s) < 0.01 and depth >= 0 and depth <= 6.5 then
                return 0.43-depth
            end
        end
    end
    error(("No door behind gate at %g, %g"):format(gate.x,gate.z))
end

local function walk(world, gate, list)
    local endZ = destination(gate, list)
    for _, shift in ipairs({-0.55,0,0.55}) do
        local x, z = gate:point(shift, 1.5)
        local player = {x = x, z = z}
        local u, v = gate:point(shift, endZ)
        assert(not world:blocked(x,z,Game.radius))
        world:move(player, u-x, v-z, Game.radius)
        assert(abs(u-player.x)+abs(v-player.z) < 0.001, ("Gate at %g, %g"):format(gate.x, gate.z))
    end
end

-- The landmark approaches cross open ground, so a clear paving plan alone is insufficient.
local function approach(world, start, x, z, width)
    local dx, dz = x-start.x, z-start.z
    local n = math.ceil(math.sqrt(dx*dx+dz*dz)/0.25)
    local pad = width+0.125
    world:solids(math.min(x,start.x)-pad, math.min(z,start.z)-pad,
                 math.max(x,start.x)+pad, math.max(z,start.z)+pad, function(box)
        if not box.garden then return end
        for i = 0, n do
            assert(not Collision.overlaps(box, start.x+dx*i/n, start.z+dz*i/n, pad), start.name)
        end
    end)
end

return function(world, sites)
    local list = entrances(world)
    approach(world, targets.muehle, 707, -1559, 6)
    approach(world, targets.pass, -894, -4052, 4)
    approach(world, targets.forst, -2872, -2711, 3.5)
    approach(world, targets.gipfel, -2041, -3388, 3.5)
    approach(world, motel, motel.x, -2090, 2.4)
    for _, site in ipairs(sites) do if site.kind == "gate" then walk(world,site,list) end end
    return #list, junctions(world)
end
