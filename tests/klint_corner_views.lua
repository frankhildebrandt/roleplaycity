local Plan = require("games.linden.klint.plan")

-- Name and tile. Each view looks along the side of a corner house or the wall of an expressway ramp.
local flanks = {
    {"flankhome",240,11808},{"flankmill",-96,12096},{"flankstore",192,12048},{"flankfoundry",-192,11856},
}

-- Look down on the pavement at a house corner, with the eye at the same place of every quadrant.
return function(view)
    local function corner(name,x,z,hour)
        local sx,sz = Plan.quadrant(x,z)
        local a,b = x+24*sx,z+24*sz
        view(name,a-13.71*sx,3.09,b-8.92*sz,a-9.66*sx,0.745,b-10.67*sz,60,hour)
    end
    corner("cornerpress",240,11760,13)
    corner("cornerpress_night",240,11760,1.58)
    corner("cornerslate",-192,11760,13)
    corner("cornergilt",528,11808,13)
    corner("cornerash",960,11856,13)
    corner("cornercrown",336,12336,13)
    corner("cornermill",-240,12096,13)
    for _,p in ipairs(flanks) do
        local sx,sz = Plan.quadrant(p[2],p[3])
        local a,b = p[2]+24*sx,p[3]+24*sz
        view(p[1],a-9.4*sx,3,b-7*sz,a-11.6*sx,0.2,b-15*sz,66,13)
    end
end
