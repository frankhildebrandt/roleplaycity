local shell = require("games.linden.vehicles.surfaces").shell
local dark, red = 0x1e2d34, 0xd02d2c

local function details(p, y)
    local s, w = p.spec, p.spec.width
    local x, z = w-0.07, s.seatZ-0.624
    p:quad({x,s.sill,s.cowl+0.086}, {w-0.185,y,s.header+0.08},
           {w-0.185,y,s.header+0.168}, {x,s.sill,s.cowl+0.181}, p.paint)
    p:quad({x,s.sill,s.pillar-0.053}, {w-0.185,y,s.pillar},
           {w-0.185,y,s.pillar+0.093}, {x,s.sill,s.pillar+0.053}, dark)
    p:quad({x,s.sill,s.quarter}, {w-0.185,y,s.hatch-0.22},
           {w-0.185,y,s.hatch-0.077}, {x,s.sill,s.screen-0.078}, p.paint)
    p:quad({x,s.sill,z-0.081}, {x,s.sill+0.119,z-0.064},
           {s.halfWidth-0.008,s.sill+0.143,z+0.047}, {s.halfWidth-0.008,s.sill+0.062,z+0.042}, dark)
    if s.sport then
        p.g:box(0,y+0.014,s.hatch+0.055, 1.38,0.055,0.221,p.accent)
    elseif s.estate then
        p:quad({0.621,y,-0.431}, {0.621,s.roofY+0.061,-0.198},
               {0.621,s.roofY+0.061,1.667}, {0.621,y,1.936}, p.accent)
        p:quad({x-0.08,s.sill,s.screen+0.006}, {x,s.sill,s.screen-0.079},
               {w-0.181,y,s.hatch-0.074}, {w-0.256,y,s.hatch+0.01}, red)
    end
end

-- Tuck the lower shell behind the outer wheel faces all the way to the tyre crowns.
return function(p)
    local s, w = p.spec, p.spec.width
    local pan = s.track+0.215*s.radius
    local y = s.roofY-0.09
    shell(p.g, {
        {s.seatY+0.174,pan-0.016,s.frontZ,s.rearZ,0.12},
        {2*s.radius+0.013,pan,s.frontZ,s.rearZ,0.12},
        {s.ridge,w,s.frontZ+0.04,s.rearZ-0.04,0.137},
        {s.sill,w-0.076,s.cowl,s.screen,0.091},
        {y,w-0.19,s.header,s.hatch,0.081,0x405963},
        {s.roofY,w-0.25,s.header+0.118,s.hatch-0.157,0.118,s.sport and p.accent or p.paint},
    }, p.paint)
    details(p, y)
    for sign = -1, 1, 2 do
        local h = s.seatY+0.18
        p:band(sign*(s.rearZ+0.008),dark, {{0,h,h+0.115}, {pan-0.111,h+0.007,h+0.113}})
    end
    p:band(s.lightZ+0.004,dark, {{0,s.lightY-0.112,s.lightY+0.074}, {s.lightX-0.08,s.lightY-0.069,s.lightY+0.074}})
    p:band(s.lightZ,p.accent, {{0,s.lightY+0.056,s.lightY+0.081}, {s.lightX-0.13,s.lightY+0.044,s.lightY+0.072}})
    p:band(s.lightZ,0xdbe7ed, {{s.lightX-0.126,s.lightY-0.061,s.lightY+0.061},
        {s.lightX+0.113,s.lightY-0.041,s.lightY+0.073}})
    local start = (s.sport or s.estate) and s.tailX-0.161 or 0
    p:band(s.tailZ,red, {{start,s.tailY-0.033,s.tailY+0.061},
        {s.tailX+0.091,s.tailY-0.055,s.tailY+0.069}})
end
