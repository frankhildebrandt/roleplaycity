local front = require("games.linden.vehicles.touring.front")
local rear = require("games.linden.vehicles.touring.rear")
local dark, rim, silver = 0x182329, 0x40525b, 0xd5d9d4

-- A recessed plate plinth sits above a turned lip that continues into the front and rear aprons.
local function bumper(p, sign)
    local s, w = p.spec, p.spec.width
    local sport = s.sport
    local h = s.seatY+0.168
    local plateZ = sign < 0 and s.frontZ or s.rearZ
    local z = plateZ+sign*0.008
    local corner = s.estate and 0.196 or 0.15
    p:wrap(z,dark, {{0,h+0.012,h+0.127}, {w-0.344,h,h+0.139}, {w-0.138,h+0.018,h+corner},
        {w+0.006,h+0.043,h+0.118,0.166}}, rim)
    p.g:box(0,s.plateY,plateZ-sign*0.026, 0.55,0.138,0.052,dark)
    if not p.near then return end
    local color = sport and rim or p.accent
    p:wrap(z+sign*0.006,color, {{0,h+0.024,h+0.037}, {w-0.344,h+0.022,h+0.049},
        {w-0.138,h+0.046,h+0.079}, {w+0.008,h+0.065,h+0.084,0.161}})
    if sign < 0 then return end
    p:band(z+0.005,0xb52029, {{w-0.324,h+0.109,h+0.136}, {w-0.141,h+0.116,h+0.149}})
    if sport then
        for side = -1, 1, 2 do
            p.g:tube(side*0.418,h+0.078,z-0.071, side*0.418,h+0.078,z+0.012, 0.062,0.059,12,silver)
            p.g:tube(side*0.418,h+0.078,z+0.011, side*0.418,h+0.078,z+0.015, 0.047,0.047,12,dark)
        end
    end
end

local function badge(p, z, y)
    if p.spec.sport then
        p:band(z,silver, {{0.004,y-0.039,y+0.049}, {0.037,y-0.023,y+0.002}, {0.061,y-0.009,y-0.005}})
        p:band(z,silver, {{0,y-0.058,y-0.048}, {0.073,y-0.025,y-0.022}})
    else
        p:band(z,silver, {{0,y-0.03,y-0.006}, {0.05,y+0.006,y+0.025}, {0.086,y+0.024,y+0.027}})
        p:band(z,silver, {{0,y+0.005,y+0.023}, {0.039,y+0.033,y+0.036}})
    end
end

return function(p)
    local s = p.spec
    bumper(p,-1)
    bumper(p,1)
    front(p)
    rear(p)
    if not p.near then return end
    badge(p,s.frontZ-0.023,s.lightY)
    badge(p,s.rearZ+0.023,s.tailY)
end
