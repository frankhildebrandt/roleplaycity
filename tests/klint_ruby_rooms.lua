if not ... then package.path = "./?.lua;./?/init.lua;" .. package.path end
local Clubs = require("games.linden.klint.clubs")
local Game = require("games.linden")
local Plan = require("games.linden.klint.clubs.ruby.plan")
local site = Clubs.sites["7 East Cut Avenue"]
local o = site.origin

-- Lanes a guest or performer takes. A disc of 1.2 metres has to pass, or the clear width of a doorway.
local lanes = {
    {"lobby",0.6,{{0,-1.45},{-0.92,-1.9},{-0.92,-3.42},{1.6,-3.42},{1.6,-5.3}}},
    {"bar",0.6,{{1.6,-5.3},{-2.31,-5.3},{-2.31,-2.13}}},
    {"west side",0.6,{{1.6,-5.3},{1.6,-5.7},{-2.6,-5.7},{-2.6,-6.15},{-3.9,-6.15},{-3.9,-13.4}}},
    {"stage",0.6,{{-3.9,-13.4},{-3.4,-13.55},{-2.9,-13.9},{-2.9,-17}}},
    {"wing",0.6,{{-2.9,-17},{-2.9,-17.7},{-4.98,-17.7},{-4.98,-15.1},{-6.35,-15.1},{-6.35,-19.2},{-6,-20.6},{1.9,-20.6}}},
    {"runway",0.45,{{-0.7,-15},{-0.7,-9.2}}},
    {"aisle",0.45,{{1.6,-5.5},{1.96,-6.5},{1.96,-13.5}}},
    {"east side",0.6,{{1.6,-5.3},{1.6,-6.5},{4.13,-6.5},{4.13,-13.35},{3.61,-13.35},{3.61,-13.85}}},
    {"corridor",0.6,{{1.8,-13.37},{3.61,-13.37},{3.61,-24.23},{0.2,-24.23}}},
}
for _,top in ipairs(Plan.cabins) do
    lanes[#lanes+1] = {"cabin",0.6,{{3.61,top-1.66},{4.75,top-1.66}}}
end

-- Walk every lane there and back in a straight line between its points.
local function walk(world)
    local guest = Game.spawn(1,"Nora")
    for _,lane in ipairs(lanes) do
        local name,radius,path = unpack(lane)
        local function go(x,z)
            world:move(guest,o.x+x-guest.x,o.z+z-guest.z,radius)
            assert(math.abs(guest.x-o.x-x)+math.abs(guest.z-o.z-z)<0.001,
                ("Ruby Rooms · %s stops at %.2f / %.2f towards %g / %g"):format(name,guest.x-o.x,guest.z-o.z,x,z))
        end
        guest.x,guest.z = o.x+path[1][1],o.z+path[1][2]
        assert(not world:blocked(guest.x,guest.z,radius),name.." starts in a wall")
        for i=2,#path do go(unpack(path[i])) end
        for i=#path-1,1,-1 do go(unpack(path[i])) end
    end
end

-- The performers' door opens from the cabin corridor.
local function backstage(world)
    local guest = Game.spawn(1,"Nora")
    guest.x,guest.z = o.x+3.6,o.z-20.6
    local action,item = Game.interaction(world,guest,{guest})
    assert(action=="open" and item.object.shape.id=="rubyrooms_buerotuer","No door to the dressing room")
    assert(Game.action(world,guest,{guest},"use"))
    Game.updateDoors(world,{guest},1,Game.radius)
    world:move(guest,-2.2,0,Game.radius)
    assert(math.abs(guest.x-o.x-1.4)<0.001,"The dressing room stays shut")
    guest.x = o.x+3.6
    assert(Game.action(world,guest,{guest},"use"))
    Game.updateDoors(world,{guest},1,Game.radius)
end

-- Look in through the open entrance and along the front. Every ray has to end before the hall.
local function privacy(world)
    local guest = Game.spawn(1,"Sam")
    guest.x,guest.z,guest.move = o.x,o.z+0.6,{x=0,z=-1}
    Game.updateDoors(world,{guest},3,Game.radius)
    assert(world.open[o.door],"Ruby Rooms stays shut")
    local rays = 0
    for eye=-16,16 do
        for _,distance in ipairs({0.3,1.2,3}) do
            for x=-13,13 do
                for z=9,48,3 do
                    for _,y in ipairs({0.6,1.7,3.2}) do
                        local a = {x=o.x+eye/4,y=1.62,z=o.z+distance}
                        assert(world:trace(a,{x=o.x+x/2,y=y,z=o.z-z/2},0)<1,
                            ("The hall shows from %g / %g at %g / %g"):format(eye/4,distance,x/2,-z/2))
                        rays = rays+1
                    end
                end
            end
        end
    end
    guest.move = nil
    Game.updateDoors(world,{},3,Game.radius)
    return rays
end

local function check(world)
    walk(world)
    backstage(world)
    print(("Ruby Rooms · %d lanes, a dressing room door and %d blocked views from the street"):format(#lanes,privacy(world)))
end

if ... then return check end
check(require("engine.world").new(Game.layout))
