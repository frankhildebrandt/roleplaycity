local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Spills = require("games.linden.scenery.traces.models.spills")
local Profile = require("games.linden.klint.lanes.profile")
local iron,stone = M.iron+0x353b3b,M.concrete+0x777973
local white,yellow = M.chalk+0xe6dcc0,M.chalk+0xd8a942

-- The two kerb cuts descend from the street crown onto the level yard.
local function drive(k,x,z,front)
    local street = z+Profile.wall-Profile.road
    k:tri(x-5,0.004,z,x-5,0.03,street,x+5,0.03,street,M.asphalt+0x51524f)
    k:tri(x-5,0.004,z,x+5,0.03,street,x+5,0.004,z,M.asphalt+0x51524f)
    if k.detail>1 then return end
    for s=-1,1,2 do
        Paint.sheet(k,x+s*3.1,0.014,front/2,0.097,-front,white)
        Paint.sheet(k,x+s*2.7,0.017,front-9,0.11,18,yellow)
        for i=1,7 do
            Paint.sheet(k,x+s*3.67,0.015,front+i*0.5,0.88,0.18,yellow,s*35)
        end
    end
    Paint.sheet(k,x,0.018,front-17.94,5.48,0.121,yellow)
    if k.detail>0 then return end
    Paint.sheet(k,x,0.018,z-0.58,5.22,0.34,iron)
    for i=-13,13 do Paint.sheet(k,x+i*0.19,0.021,z-0.58,0.114,0.276,0x1e2224) end
    for _,u in ipairs({-0.84,0.84}) do
        Paint.stroke(k,0.011,0.18,0x444545,{x+u,-1,x+u,-6,x+u-0.034,-9.6,x+u+0.12,front+0.4})
    end
end

local function fence(k,x,z,w)
    local n = math.ceil(w/3.5)
    k:box(x,0.21,z,w,0.42,0.25,stone)
    k:box(x,2.38,z,w,0.1,0.16,iron)
    for i=0,n do
        k:box(x+w*(i/n-0.5),1.25,z,0.13,2.5,0.17,iron)
    end
    if k.detail>1 then return end
    for i=0,n*8-1 do k:box(x+w*((i+0.5)/(8*n)-0.5),1.38,z,0.043,1.94,0.065,iron) end
    k:box(x,1.23,z,w,0.067,0.093,iron)
end

local function screen(k,x,z,d,paint)
    k:box(x,0.28,z,0.28,0.56,d,stone)
    k:box(x,1.47,z,0.16,1.88,d,M.iron+paint)
    if k.detail>1 then return end
    for i=0,math.floor(d/2) do k:box(x,1.25,z+i*2-d/2,0.24,2.5,0.082,iron) end
end

local function edge(b,p)
    local d = p.depth-1
    for s=-1,1,2 do
        b:part(screen,s*36.46,-p.depth/2,d,p.paint)
        b:solid(s*36.46,1.21,-p.depth/2,0.28,2.42,d)
        for _,span in ipairs({{1.8,11.67},{22.33,36.46}}) do
            local x,w = s*(span[1]+span[2])/2,span[2]-span[1]
            b:part(fence,x,-0.5,w)
            b:solid(x,1.23,-0.5,w,2.46,0.25)
        end
    end
    b:wall(0,1.35,-p.depth+0.5,73.19,2.7,0.28,M.iron+p.paint)
end

local function lamp(k,x,z)
    k:post(x,0,z,0.21,0.74,stone)
    k:post(x,0.73,z,0.109,6.6,iron,0.076)
    k:box(x,7.23,z,3.8,0.124,0.185,iron)
    for s=-1,1,2 do
        k:box(x+s*1.76,7.15,z,0.68,0.14,1.18,iron)
        k:box(x+s*1.76,7.07,z,0.59,0.052,1.11,0x18fff2d6)
    end
end

local function wear(k,x,z)
    if k.detail==0 then Spills.oelhaut(k:at(x,0.016,z,31)) end
end

return function(b,p)
    local enclosed = p.kind=="salvage" or p.kind=="recovery"
    if enclosed then edge(b,p) end
    for s=-1,1,2 do
        b:box(s*18.5,-0.096,-p.depth/2,37,0.2,p.depth,M.asphalt+0x535553)
        b:part(drive,s*17,0,p.front)
        local x,z = s*24,p.kind=="used" and -4.5 or -2
        b:part(lamp,x,z)
        b:solid(x,3.64,z,0.42,7.28,0.42)
        b:light(x,6.88,z,13,p.light,1.35)
        if p.kind~="new" then b:part(wear,s*15.3,p.front+3.46) end
    end
    b:box(0,0.006,p.front/2,3.3,0.006,-p.front,M.flags+0x99978c,2)
end
