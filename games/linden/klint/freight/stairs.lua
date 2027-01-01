local M = require("games.linden.scenery.materials")
local plate, rail = M.iron+0x4b5250, M.iron+0xd09139
local Stairs = {ladder={x=1.6,z=2.7}}
local rise, reach, foot = 2.9, 1.7, 3.1

local function guard(k,x,y,z,u,v,w,level)
    k:rod(x,y+level,z,u,v+level,w,0.03,rail,k.detail == 0 and 5 or 3)
end

local function landing(k,x,y,z)
    k:box(x,y,z,1.3,0.07,2,plate)
    if k.detail > 1 then return end
    local out = x > 0 and 1 or -1
    for _,level in ipairs({0.55,1.05}) do guard(k,x+out*0.63,y,z-1,x+out*0.63,y,z+1,level) end
    for t = -1,1 do k:post(x+out*0.63,y,z+t*0.97,0.026,1.05,rail,0.026,4) end
end

-- Flights zigzag up the outer face of one crane leg. Each one follows the lean of the leg from (X, Z) to (U, W).
function Stairs.draw(k,x,z,u,w,h)
    local function leg(y)
        local t = (y-1.76)/(h-1.76)
        return x+(u-x)*t,z+(w-z)*t+1.9
    end
    local count = math.floor((h-foot)/rise)
    for i = 0,count-1 do
        local side,a,b = 1-i%2*2,foot+i*rise,foot+(i+1)*rise
        local p,q = leg(a)
        local r,s = leg(b)
        local sx,ex = side*reach,-side*reach
        landing(k:at(p,0,q),sx,a,0)
        for t = -1,1,2 do
            if t == 1 or k.detail < 2 then
                k:rod(p+sx,a,q+t*0.38,r+ex,b,s+t*0.38,0.07,plate,4)
            end
            if k.detail < 2 then guard(k,p+sx,a,q+t*0.42,r+ex,b,s+t*0.42,1) end
        end
        if k.detail == 0 then
            for j = 1,9 do
                local f = j/10
                k:box(p+sx+(r+ex-p-sx)*f,a+rise*f,q+(s-q)*f,0.3,0.035,0.76,plate)
            end
        end
    end
    local p,q = x+Stairs.ladder.x,z+Stairs.ladder.z
    for t = -1,1,2 do k:rod(p,0.05,q+t*0.24,p,foot+1,q+t*0.24,0.035,rail,4) end
    if k.detail > 0 then return end
    for y = 0.4,foot,0.32 do k:rod(p,y,q-0.24,p,y,q+0.24,0.022,plate,4) end
end

return Stairs
