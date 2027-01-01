local Game = require("games.linden")
local Sites = require("games.linden.klint.motors.sites")
local hoists = require("tests.klint_hoists")

-- Routes through Highside Cycles in the frame of the yard, past every station with the full width of a person.
local routes = {
    workshop = {0,-14.6, 0,-21.4, -3.4,-21.4, -3.4,-24.6, -8,-24.6, -8.3,-32.5, -13,-32.5, -13,-22.2,
        -19.6,-22.2, -21.5,-22.6, -19.6,-22.2, -19.6,-28.6, -22.6,-28.6},
    shop = {0,-14.6, 3.2,-20, 3.2,-27.4, 7,-27.4, 7,-32.3, 12.6,-32.3, 12.6,-24.6, 19.4,-24.6, 19.4,-21,
        22.5,-21, 22.5,-22.7, 22.3,-27, 22.6,-29.4},
}
local seats = {{22.25,-16.9},{20.7,-16.3},{20.7,-19.7}}

local function person(p,x,z)
    local player = Game.spawn(1,"Robin")
    player.x,player.z = Sites.point(p,x,z)
    return player
end

return function(world,p)
    for name,route in pairs(routes) do
        local player = person(p,route[1],route[2])
        for i=3,#route,2 do
            local x,z = Sites.point(p,route[i],route[i+1])
            world:move(player,x-player.x,z-player.z,Game.radius)
            assert(math.abs(player.x-x)+math.abs(player.z-z)<0.001,
                ("%s %s blocked at %.1f / %.1f"):format(p.name,name,route[i],route[i+1]))
        end
    end
    for _,seat in ipairs(seats) do
        local player = person(p,seat[1],seat[2])
        local place = ("%s seat at %.1f / %.1f"):format(p.name,seat[1],seat[2])
        assert(not world:blocked(player.x,player.z,Game.radius),place)
        assert(Game.action(world,player,{player},"use") and player.state.sitting,place)
        assert(Game.action(world,player,{player},"use") and not player.state.sitting,place)
    end
    -- Nobody walks through the glass between shop and workshop.
    for _,z in ipairs({-16,-26}) do
        local x,w = Sites.point(p,-2.05,z)
        assert(world:blocked(x,w,Game.radius),p.name.." has a gap in its screen")
    end
    hoists(world)
end
