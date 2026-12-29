local Game = require("games.linden")
local Levels = require("games.linden.levels")
local Walk = require("tests.polizei_walk")
local step = Game.radius

-- Stand at an actual interaction point, including both sides of the archive and each sleeping aisle.
local visits = {
    bogen = {
        seats = 2,
        areas = {{0,-7.42}, {-4.49,-6.76}, {4.38,-8.51}, {0,6}},
        solids = {{-6.79,.52}, {6.79,9.48}, {4.9,-7.45}},
    },
    deck = {
        seats = 4,
        areas = {{0,5}, {0,9.3}, {-3.74,7.99}, {3.74,7.99}, {-4.41,5.31}},
        solids = {{-6.29,5}, {6.29,5}, {0,9.89}, {3.95,8.76}},
    },
    glutbucht = {
        seats = 9,
        areas = {{-9,-4.82}, {-4,10.1}, {5.94,10.5}, {8.84,-5.15}, {1.49,1}, {0,-.52},
                 {-13.32,10.59}, {-13.74,8.6}, {-12.99,6.51}, {-14.24,6.47}, {-6.41,2.52}, {15,1}},
        solids = {{0,1}, {-13.3,9.68}, {-15.03,8.6}, {0,3.85}},
    },
    wurzel = {
        seats = 15,
        areas = {{-4.26,-11.99}, {-15.27,-.472}, {-3.58,12.08}, {.48,0}, {10.21,-8.75},
                 {6.25,-10.51}, {4.33,-8.12}, {5.72,8.23}, {4.49,-13.22}},
        solids = {{7.4,-12.2}, {-1.56,0}, {-17.12,-.57}},
    },
    faerberei = {
        seats = 7,
        areas = {{6.24,0}, {.61,2.55}, {2.71,-6.35}, {-1.08,-7.65}, {-4.46,-7.73},
                 {-7.68,-4.82}, {-9.35,3.18}, {-5.23,3.17}, {-10.58,-.55}},
        solids = {{7.6,4.35}, {.35,-6.54}, {-2.6,0}, {-11.16,3.18}, {-6.8,2.53}},
    },
    schrott = {
        seats = 9,
        areas = {{41,-2}, {23.4,-2}, {14.86,-2}, {23.25,-7.76}, {20,-9.41}, {21.21,-12.21},
                 {15.56,22.69}, {21.93,23.2}, {29.58,23.2}, {8.12,10.28}, {1.7,-8.81}, {29,-21},
                 {15.18,-31.79}},
        solids = {{41.99,-22}, {23.1,-8.94}, {23.5,.59}, {-31,-25.72}, {21.93,26.207},
                  {6.04,10.28}, {-13.06,-11.81}},
    },
}

-- Every edge is a complete movement with the game's player radius. The upper floor ends at the railing.
local function flood(world, site, x, z, floor)
    local queue = {{i = 0, j = 0, x = x, z = z}}
    local seen = {[0] = true}
    assert(not world:blocked(x, z, step))
    local function enter(prev, i, j)
        local key = i+1024*j
        if seen[key] then return end
        seen[key] = true
        local u, v = x+i*step, z+j*step
        if math.abs(u-site.x) > site.rx+5 or math.abs(v-site.z) > site.rz+1 then return end
        if floor > 0 and not Levels.supports(world.objects, floor, u, v) then return end
        local p = {i = i, j = j, x = prev.x, z = prev.z}
        world:move(p, u-prev.x, v-prev.z, step)
        if math.abs(p.x-u) + math.abs(p.z-v) < .001 then queue[#queue+1] = p end
    end
    for _, p in ipairs(queue) do
        enter(p, p.i+1, p.j)
        enter(p, p.i-1, p.j)
        enter(p, p.i, p.j+1)
        enter(p, p.i, p.j-1)
    end
    return queue
end

local function accessible(world, queue, x, z)
    for _, p in ipairs(queue) do
        if (p.x-x)^2 + (p.z-z)^2 < step^2 then
            local visitor = {x = p.x, z = p.z}
            world:move(visitor, x-p.x, z-p.z, step)
            if math.abs(visitor.x-x) + math.abs(visitor.z-z) < .001 then return true end
        end
    end
end

return function(base, target, site, floor)
    local id = floor == 1 and "deck" or target.id
    local plan, world = visits[id], Levels.view(base, floor)
    local queue = flood(world, site, target.x, floor == 1 and site.z+1 or target.z, floor)
    for _, spot in ipairs(plan.areas) do
        local x, z = site.x+spot[1], site.z+spot[2]
        assert(accessible(world, queue, x, z), ("No route at %s %.2f / %.2f"):format(id, unpack(spot)))
        local name = Game.location(base, {x = x, z = z, state = {floor = floor}})
        assert(name:sub(1, #target.name) == target.name, name)
    end
    for _, solid in ipairs(plan.solids) do
        assert(world:blocked(site.x+solid[1], site.z+solid[2], .1),
               ("No collision at %s %.2f / %.2f"):format(id, unpack(solid)))
    end
    Walk.seats(world, queue, plan.seats, Game, floor)
    print(("%s  %d reachable points, %d standing places, %d seats"):format(id, #queue, #plan.areas, plan.seats))
end
