local Game = require("games.linden")
local Lanes = require("games.linden.island.lanes")

-- Walk from the street into each room and inspect both sides of the hull and the hidden door.
-- A true waypoint uses a seat. A number is the expected floor level relative to the apron.
local routes = {
    zolltor = {
        {0,41}, {0,4.4}, {-9,4.4}, {-9,9.21}, {-6.62,9.21}, {-6.62,8.07,true}, {-5.5,8.07,true},
        {-6.62,9.21}, {-9,9.21}, {-9,4.4}, {0,4.4}, {0,0}, {5.8,0}, {5.8,-7.76}, {5.8,0},
        {-3.34,0}, {-3.34,-4.43}, {-5.4,-4.43,true}, {-6.52,-4.43,true}, {-3.34,-4.43},
        {0,-4.43}, {0,-14}, {13.42,-14}, {13.42,38},
    },
    altewerft = {
        {0,45}, {0,17}, {-10.5,17}, {-10.5,-6.41}, {-10.78,-6.41,true}, {-9.66,-6.41,true},
        {-10.5,-6.41}, {-10.5,17}, {0,17}, {0,8.5}, {-4.75,8.5}, {-4.75,-14.8,-1.5},
        {4.75,-14.8,-1.5}, {4.75,17}, {10.5,17}, {10.5,9.86,true}, {10.5,8.74,true},
    },
    kolben = {
        {0,42}, {0,1.62}, {-2.13,1.62,true}, {-3.99,1.62,true}, {-5.41,1.62,true}, {-7.27,1.62,true},
        {2.13,1.62,true}, {3.99,1.62,true}, {5.41,1.62,true}, {7.27,1.62,true},
        {6.1,0.16}, {4.3,0.16,true}, {2.58,0.16,true}, {0.86,0.16,true}, {-0.86,0.16,true},
        {-2.58,0.16,true}, {-4.3,0.16,true}, {6.1,0.16}, {6.1,-3.39}, {-4.7,-3.39},
    },
    glutkaje = {
        {0,20}, {0,-0.36}, {-3.72,-0.36,true}, {-4.84,-0.36,true}, {0,-0.36}, {0,-5.63},
        {-1.75,-5.63,true}, {-2.87,-5.63,true}, {-0.34,-5.63,true}, {0.78,-5.63,true},
        {2.19,-5.23,true}, {2.19,-4.11,true}, {0,-4.11}, {0,0}, {4.83,0}, {4.83,2.77},
        {3.25,2.77}, {3.25,4.88}, {4.53,4.88,true}, {5.65,4.88,true}, {8,4.88}, {8,-2,-0.84}, {8,4.88,0},
    },
    nachlauf = {
        {0,40}, {0,1.45}, {-3.86,1.45,true}, {-4.98,1.45,true}, {-4.98,9}, {-9,9}, {-9,-10.65},
        {4,-10.65}, {4,-6.33,0.82}, {2.14,-6.33,true}, {1.02,-6.33,true}, {5.86,-6.33,true},
        {6.98,-6.33,true}, {4,-6.33}, {4,-10.65,0},
    },
}

local function sit(world, p, used)
    local x, z = p.x, p.z
    local verb, seat = Game.interaction(world,p,{p})
    assert(verb == "sit", ("No seat at %.2f / %.2f"):format(x,z))
    assert(Game.action(world,p,{p},"use") and p.state.sitting and p.x == seat.x and p.z == seat.z)
    for _, other in ipairs(used) do assert(other.x ~= p.x or other.z ~= p.z, "Visited the same seat twice") end
    used[#used+1] = seat
    world.grid:prune({},0)
    assert(Game.action(world,p,{p},"use") and not p.state.sitting and p.x == x and p.z == z)
end

return function(world, site)
    local p, used = Game.spawn(1,"Gast"), {}
    for i, point in ipairs(routes[site.id]) do
        local x, z = site:point(point[1],point[2])
        if i == 1 then
            assert(Lanes.nearest(x,z) < 0 and not world:blocked(x,z,Game.radius))
            p.x, p.z = x, z
        end
        local dx, dz = x-p.x, z-p.z
        local distance = math.sqrt(dx^2+dz^2)
        if distance > 0 then
            local move = {x = dx/distance, z = dz/distance}
            for tick = 1, 120+math.ceil(45*distance) do
                Game.step(world,p,move,1/60)
                assert(not p.state.lift and not p.state.ragdoll, "Fell at " .. site.id)
                if tick%10 == 1 then
                    local _, cover = world.terrain.sample(p.x,p.z)
                    assert(cover == "town", ("Unpaved way at %s #%d"):format(site.id,i))
                end
                if (p.x-x)^2+(p.z-z)^2 < 0.03^2 then break end
            end
        end
        assert((p.x-x)^2+(p.z-z)^2 < 0.03^2,
               ("Blocked at %s #%d near %.2f / %.2f"):format(site.id,i,p.x,p.z))
        if point[3] == true then sit(world,p,used)
        elseif point[3] then assert(math.abs(world:height(x,z)-site.y-point[3]) < 0.01) end
    end
    assert(#used == #site.seats)
end
