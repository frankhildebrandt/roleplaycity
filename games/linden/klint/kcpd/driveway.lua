local Ramp = require("games.linden.klint.kcpd.ramp")
local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Profile = require("games.linden.klint.lanes.profile")
local left,right = Ramp.left,Ramp.right
local mid = (left+right)/2
local iron,stone = M.iron+0x343d40,M.concrete+0x88867d
local yellow,white = M.chalk+0xe3aa3e,M.chalk+0xd8d5be
local light = 0x18ffedbd
local Driveway = {}

-- Swept panels sample the tyre profile at each metre, including both vertical curves.
local function strip(k,x,u,a,b,lift,color)
    local y,h = Ramp.slope(a)+lift,Ramp.slope(b)+lift
    k:tri(x,y,a,x,h,b,u,h,b,color)
    k:tri(x,y,a,u,h,b,u,y,a,color)
end

local function lane(k,x,dir)
    Paint.sheet(k,x,0.036,-1.92,0.28,1.93,white)
    k:tri(x-0.8*dir,0.036,-1.75+dir*0.49,x,0.036,-1.75+dir*1.6,
          x+0.8*dir,0.036,-1.75+dir*0.49,white)
end

local function edge(k,x,side)
    k:box(x,0.19,19,0.34,0.42,38,stone)
    k:rod(x,1.16,0.1,x,1.16,38,0.057,iron,8)
    k:rod(x,0.76,0.1,x,0.76,38,0.029,iron,6)
    for i=0,19 do
        local z = 0.1+1.99*i
        k:box(x,0.77,z,0.087,0.78,0.087,iron)
        if i%4==1 then
            local y = Ramp.slope(z)+0.48
            k:box(x+side*0.14,y,z,0.10,0.23,0.53,iron)
            k:box(x+side*0.193,y,z,0.017,0.12,0.40,light)
        end
    end
    k:box(x,0.59,0.03,0.39,1.19,0.32,iron)
    for j=0,2 do k:box(x,0.39+j*0.27,0.03,0.4,0.13,0.33,yellow) end
end

-- A blue parking symbol at the junction keeps the two driveways distinct.
local function sign(k)
    k:post(38.26,0,0.47,0.07,3.54,iron)
    k:box(38.26,2.95,0.43,1.04,1.22,0.16,iron)
    k:box(38.26,2.95,0.341,0.97,1.15,0.028,M.backlit+0x134176)
    k:box(38.52,2.95,0.32,0.13,0.82,0.027,M.backlit+0xffefd3)
    for _,y in ipairs({2.95,3.295}) do k:box(38.316,y,0.32,0.4,0.13,0.027,M.backlit+0xffefd3) end
    k:box(38.08,3.12,0.32,0.13,0.46,0.027,M.backlit+0xffefd3)
end

function Driveway.draw(k)
    local verge = Profile.wall-Profile.road
    k:box(26,-0.05,-verge/2,8,0.16,verge,M.asphalt+0x464745)
    k:box(mid,-0.05,-verge/2,9,0.16,verge,M.asphalt+0x464745)
    for j=0,Ramp.run-1 do
        strip(k,left,right,j,j+1,0,M.concrete+0x605f5a)
        if k.detail<2 then
            strip(k,mid-0.07,mid+0.07,j,j+1,0.008,yellow)
            strip(k,left+0.41,left+0.53,j,j+1,0.008,white)
            strip(k,right-1.42,right-0.34,j,j+1,0.007,M.concrete+0x867f70)
            strip(k,right-1.49,right-1.36,j,j+1,0.013,yellow)
        end
    end
    if k.detail>2 then return end
    lane(k,41.37,1)
    lane(k,45.10,-1)
    edge(k,left,1)
    edge(k,right,-1)
    sign(k)
    k:rod(left,1.16,38,right,1.16,38,0.06,iron,8)
    k:rod(left,0.76,38,right,0.76,38,0.03,iron,6)
    for i=1,3 do k:box(left+i*2.25,0.55,38,0.087,1.15,0.087,iron) end
    k:box(mid,0.15,38,9,0.32,0.35,stone)
    k:box(mid,-0.58,38,9,0.68,0.31,iron)
    for i=-8,8 do k:box(mid+i*0.5,-0.63,37.83,0.25,0.26,0.04,yellow) end
    if k.detail>0 then return end
    k:box(mid,-4.50,38.52,8.5,0.024,0.31,iron)
    for i=-36,36 do k:box(mid+i*0.115,-4.48,38.52,0.035,0.012,0.30,stone) end
end

return Driveway
