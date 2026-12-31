local Decks = require("games.linden.klint.parking.decks")
local Lift = require("games.linden.klint.parking.lift")
local Rooms = require("games.linden.klint.parking.rooms")
local M = require("games.linden.scenery.materials")
local track = require("games.linden.vehicles.chassis").track
local Garage = {}
local concrete,steel,amber = M.concrete+0x9d9a8d,M.iron+0x303d42,M.iron+0xffbc47
local pitch = Decks.pitch

-- Landing tolerance lets the front overhang cross the lip before the rear axle arrives.
local function slab(b,y)
    local function panel(x,z,w,d,step)
        b:wall(x,y-0.11,z,w,0.22,d,M.concrete+0x6a6b67,step)
    end
    for s=-1,1,2 do panel(s*13.5,-12.4,7,7.2,0.48) end
    panel(0,1.6,34,20.8)
    panel(-5.5,13,23,2,0.24)
    panel(14.5,13,5,2,0.24)
    panel(0,15,34,2)
end

-- The stairs have independent landings and an uninterrupted two-metre return passage.
local function core(b)
    local top = (b.site.floors-1)*pitch
    for _,v in ipairs({12,14}) do
        b:solid(9,top/2+0.6,v,6,top+1.2,0.125)
        for n=0,b.site.floors-2 do
            for i=0,3 do
                local x = 6+i*2
                b:box(x,pitch*(n+i/3)+0.48,v,0.062,1.04,0.062,steel)
            end
        end
    end
    for n=0,b.site.floors-2 do
        local rise,run = pitch/Decks.steps,6/Decks.steps
        for i=0,Decks.steps-1 do
            local x,y = 6+(i+0.5)*run,n*pitch+i*rise
            b:box(x,y-0.14,13,run,0.28,2,concrete)
            b:box(x-run/2+0.026,y+0.004,13,0.05,0.008,1.95,amber)
        end
    end
    for _,v in ipairs({-8.8,-15.86}) do b:wall(0,top/2+1.55,v,20,top+3.1,0.2,concrete) end
    for _,endcap in ipairs({{10.8,0,12.8},{-10.8,top,5.2}}) do
        local x,y,u = unpack(endcap)
        b:wall(x,y+0.59,-12.4,0.19,1.18,7.2,concrete)
        b:box(x,y+1.17,-12.4,0.23,0.13,7.2,amber)
        b:wall(u,y+0.55,13,0.12,1.1,2,steel)
        local side = x>0 and 1 or -1
        b:wall(x-0.4*side,y+0.59,-8.8,0.8,1.18,0.2,concrete)
        for _,v in ipairs({12,14}) do b:wall(u-0.4*side,y+0.55,v,0.8,1.1,0.12,steel) end
    end
end

local function facade(b,y,n)
    local p = b.site
    local tone = M.iron+p.tint
    for s=-1,1,2 do
        b:wall(s*16.85,y+0.55,0,0.3,1.1,32,concrete)
        b:wall(s*13.5,y+0.55,-15.85,7,1.1,0.3,concrete)
        if n>0 then
            b:wall(s*8.5,y+0.56,15.85,17,1.12,0.3,concrete)
            b:box(s*8.5,y+1.12,15.85,17,0.09,0.4,tone)
        end
        for _,v in ipairs({-15.69,-8.7,0,8.7,15.69}) do
            b:wall(s*16.72,y+1.45,v,0.52,2.9,0.53,steel)
            b:box(s*16.72,y+0.6,v,0.565,1.2,0.58,tone)
        end
        b:box(s*16.91,y+2.77,0,0.25,0.29,32,tone)
    end
    for _,x in ipairs({-15.95,-11.6,-6.2,6.2,11.6,15.95}) do
        b:wall(x,y+1.45,15.76,0.37,2.9,0.44,steel)
    end
    b:box(0,y+2.75,15.89,34,0.37,0.29,tone)
    b:box(0,y+2.554,15.93,34,0.045,0.26,amber)
    b:box(0,y+1.39,-8.665,3.54,1.11,0.08,tone)
    b:sign("P  "..n,0,y+1.39,-8.61,0.65,0)
    for _,x in ipairs({-12,0,12}) do
        b:box(x,y+2.81,0,3.27,0.14,0.43,steel)
        b:box(x,y+2.727,0,3.11,0.04,0.31,0x18e3f3ff)
        b:light(x,y+2.6,0,8,0xe3f3ff,1.12)
    end
    b:light(9,y+2.48,10,6,0xffdcaf,0.9)
    for s=-1,1,2 do b:light(s*13.4,y+2.54,-11.8,6,0xffdfac,1.1) end
end

function Garage.build(b)
    local p = b.site
    for n=0,p.floors-1 do
        local y = n*pitch
        slab(b,y)
        facade(b,y,n)
        Lift.build(b,n)
    end
    b:box(9,-0.13,13,6,0.22,2,M.concrete+0x5a5b58)
    core(b)
    Rooms.build(b)
    b:wall(0,p.floors*pitch-0.11,0,34,0.22,32,concrete)
    b:wall(11.57,0.59,15.85,10.36,1.18,0.3,concrete)
    b:wall(0,2.74,16.09,7.8,0.56,0.16,steel)
    b:sign("2.30 m",0,2.83,16.19,0.29,0)
    b:box(0,4.52,16.07,1.82,1.94,0.16,M.backlit+0x14568a)
    b:sign("P",0,4.52,16.17,1.41,0)
    b:light(0,2.31,16.32,5,0xffe6bc,1.1)
    for s=-1,1,2 do
        b:solid(s*3.65,1.28,15.86,0.31,2.56,0.36)
        b:wall(s*3.65,0.51,13.4,0.27,1.02,4.96,steel)
        b:box(s*3.65,1.02,13.4,0.3,0.08,4.96,amber)
    end
    if p.floors==4 then b:solid(0,35.2,0,29,45.6,27) end
end

-- Run, steering offset and half-width. Both turns open towards the aisles at +Z.
local wheelPath = {
    {-11.42,0.84,0.045}, {-10,0.23,0.18}, {-9,0.07,0.16}, {-8,0.01,0.14},
    {-4,-0.05,0.13}, {4,0.035,0.14}, {8,0.08,0.13}, {9,0.15,0.16},
    {10,0.31,0.19}, {11.38,0.88,0.06},
}

-- Plain paint gives smoother highlights than porous concrete. Taper out on the turning pads.
function Garage.rampTracks(k)
    for lane=-1,1,2 do
        local polish = lane==1 and 0x585a55 or 0x5d5e59
        for side=-1,1,2 do
            local centre = -12.4+1.6*lane+side*track
            local x,y,left,right
            for _,point in ipairs(wheelPath) do
                local u,offset,r = unpack(point)
                local h = Decks.rise(u)+0.005
                local a,b = centre+offset-r,centre+offset+r
                if x then
                    k:tri(x,y,left,x,y,right,u,h,b,polish)
                    k:tri(x,y,left,u,h,b,u,h,a,polish)
                end
                x,y,left,right = u,h,a,b
            end
        end
    end
end

-- Recess the office tower behind the limestone rim of the Pilot Avenue podium.
function Garage.tower(k)
    local base = 4*pitch
    k:box(0,35.2,0,29,45.6,27,M.glass+0x31434b)
    for i=0,12 do
        k:box(0,base+3.8*i,0,29.4,0.61,27.4,concrete)
    end
    for s=-1,1,2 do
        for i=-5,5 do
            k:box(i*2.83,35.2,s*13.56,0.32,45.6,0.46,steel)
            k:box(s*14.56,35.2,i*2.6,0.46,45.6,0.32,steel)
        end
    end
    k:box(0,59.25,0,19,2.48,13,steel)
end

return Garage
