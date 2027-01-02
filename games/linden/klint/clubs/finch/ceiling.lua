local M = require("games.linden.scenery.materials")
local Ceiling = {}
local plaster,field = M.plaster+0x2f5c52,M.plaster+0x1c443d
local gold,black = M.lacquer+0xc59b5d,M.iron+0x1d1f20
local opal = 0x01ffe2b4
-- The round coffer over the dance floor interrupts the grid. Metres from the entrance.
local round = {z=-9,r=3.45}
local long,cross = {-5.2,-2.6,0,2.6,5.2},{-1.3,-3.7,-6.1,-8.5,-10.9,-13.3,-15.7}
local pitch = 2.4
local spots = 8

-- One coffer beam with a gilded bead along both lower edges.
local function beam(k,x,z,w,d)
    k:box(x,3.66,z,w,0.18,d,plaster)
    if k.detail>0 then return end
    for s=-1,1,2 do
        if w>d then k:box(x,3.574,z+s*(d/2-0.012),w-0.01,0.018,0.03,gold)
        else k:box(x+s*(w/2-0.012),3.574,z,0.03,0.018,d-0.01,gold) end
    end
end

-- Cut a beam where it would cross the round coffer.
local function across(k,z)
    local half = math.sqrt(math.max(0,round.r^2-(z-round.z)^2))
    if half==0 then return beam(k,0,z,13.9,0.24) end
    for s=-1,1,2 do beam(k,s*(6.95+half)/2,z,6.95-half,0.24) end
end

local function along(k,x)
    local half = math.sqrt(math.max(0,round.r^2-x^2))
    if half==0 then return beam(k,x,-9,0.22,17.9) end
    beam(k,x,(round.z+half)/2,0.22,-(round.z+half))
    beam(k,x,(round.z-half-17.95)/2,0.22,17.95+round.z-half)
end

-- A lamp in a brass cup fills every second field, a fretted air grille the others.
local function fitting(k,x,z,lit)
    k:box(x,3.738,z,1.9,0.02,1.7,field)
    if lit then
        k:post(x,3.69,z,0.16,0.045,gold,0.19,16)
        k:post(x,3.672,z,0.115,0.02,opal,nil,16)
        return
    end
    k:post(x,3.71,z,0.26,0.025,gold,nil,20)
    for i=1,3 do k:post(x,3.71-i*0.004,z,0.26-i*0.06,0.006,i%2==1 and black or gold,nil,20) end
end

-- Small brass spotlights ride on the rim of the round coffer and follow the couples.
local function spotlight(k,a)
    local x,z = (round.r-0.1)*math.sin(a),round.z+(round.r-0.1)*math.cos(a)
    local f = k:at(x,3.48,z,math.deg(a)+180)
    f:post(0,0.05,0,0.014,0.2,gold)
    for s=-1,1,2 do f:box(s*0.066,-0.01,0,0.008,0.14,0.03,gold) end
    f:tube(0,0.05,-0.09,0,-0.06,0.1,0.05,0.064,12,black)
    f:rod(0,-0.06,0.1,0,-0.068,0.114,0.066,gold,12)
    f:rod(0,-0.066,0.11,0,-0.07,0.118,0.052,opal,12)
end

function Ceiling.draw(k)
    for _,z in ipairs(cross) do across(k,z) end
    for _,x in ipairs(long) do along(k,x) end
    if k.detail>0 then return end
    for i=1,#long-1 do
        for j=0,#cross do
            local x,z = (long[i]+long[i+1])/2,cross[1]-(j-0.5)*pitch
            local away = math.sqrt(x^2+(z-round.z)^2)
            if away>round.r+1.25 and z< -0.2 and z> -17.6 then fitting(k,x,z,(i+j)%2==0) end
        end
    end
    k:loop(0,3.56,round.z,round.r,round.r,0.02,gold,false,48)
    for i=1,spots do spotlight(k,(i-0.5)*2*math.pi/spots) end
end

return Ceiling
