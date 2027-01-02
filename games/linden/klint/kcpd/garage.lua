local Ramp = require("games.linden.klint.kcpd.ramp")
local Driveway = require("games.linden.klint.kcpd.driveway")
local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local report = require("games.linden.klint.lamp")
local Garage = {entry=Ramp.entry,height=Ramp.height,layer=Ramp.layer}
local stone,navy = M.concrete+0x938f83,M.plaster+0x223c4e
local steel,gold = M.iron+0x3e4748,M.iron+0xd99928
local white,amber = M.chalk+0xe2dac1,M.chalk+0xeab248
local rows = {0.72,20.5,40.5,63.9}
local columns = {7,20,33}
local aisles = {10.5,30.5,52}

-- One set of dimensions for the retaining walls, the rim and the ceiling above the cars.
local function shell(box)
    require("games.linden.klint.kcpd.stairs").slab(box,9,-0.152,32,60,0.296,70,stone)
    box(49.5,-0.152,32,3,0.296,70,stone)
    box(43.5,-0.152,52.5,9,0.296,29,stone)
    box(10.5,-2.25,0,57,4.5,0.32,stone)
    box(15,-2.25,65,66,4.5,0.32,stone)
    box(-18,-2.25,32.5,0.32,4.5,65,stone)
    box(48,-2.25,32.5,0.32,4.5,65,stone)
    box(39,-2.25,19,0.32,4.5,38,stone)
end

function Garage.fit(solid)
    shell(function(x,y,z,w,h,d) solid(x,y,z,w,h,d) end)
    for _,x in ipairs({39,48}) do solid(x,0.59,19,0.4,1.19,38) end
    solid(43.5,0.06,38,9,2.0,0.35)
    solid(38.26,1.77,0.47,0.17,3.54,0.17)
    for _,z in ipairs(rows) do
        for _,x in ipairs(columns) do solid(x,-2.25,z,0.72,4.5,0.72) end
    end
end

local function pier(k,x,z)
    k:box(x,-2.25,z,0.64,4.5,0.64,stone)
    k:box(x,-3.49,z,0.66,2.02,0.66,navy)
    k:box(x,-2.61,z,0.67,0.12,0.67,gold)
    k:box(x,-4.04,z,0.72,0.90,0.72,steel)
    for side=-1,1,2 do
        k:box(x+side*0.338,-4.01,z,0.055,0.89,0.73,gold)
        k:box(x+side*0.338,-4.01,z,0.064,0.38,0.74,steel)
    end
end

local function bays(k,z,dir)
    local head = z+dir*0.52
    Paint.sheet(k,20,-4.484,head,26,0.095,amber)
    for i=0,8 do
        local x = 7+i*3.25
        Paint.sheet(k,x,-4.486,head+dir*2.6,0.105,5.2,white)
        if i<8 then
            k:box(x+1.625,-4.432,head+dir*0.68,1.7,0.134,0.20,steel)
            for s=-1,1,2 do k:box(x+1.625+s*0.56,-4.423,head+dir*0.68,0.35,0.14,0.21,gold) end
        end
    end
end

local function services(k)
    for _,z in ipairs(aisles) do
        for _,x in ipairs({0,10,20,30,39}) do
            if x<39 or z==52 then
                k:box(x,-0.67,z,3.27,0.14,0.43,steel)
                k:box(x,-0.753,z,3.12,0.039,0.31,0x01e3f3ff)
                for s=-1,1,2 do k:box(x+s*1.26,-0.45,z,0.055,0.37,0.055,steel) end
            end
        end
    end
    for _,x in ipairs({5,35}) do
        k:rod(x,-0.69,0.18,x,-0.69,64.83,0.11,M.iron+0x982e1c,8)
        k:box(x+0.67,-0.67,32.5,0.81,0.37,64.6,steel)
        for z=3,63,6 do
            k:box(x+0.43,-0.88,z,1.45,0.07,0.079,stone)
            for s=-1,1,2 do k:box(x+0.43+s*0.69,-0.561,z,0.041,0.56,0.059,steel) end
        end
    end
end

function Garage.draw(k)
    shell(function(...) k:box(...) end)
    Driveway.draw(k)
    if k.detail>1 then return end
    k:box(15,-4.63,32.5,66,0.26,65,M.concrete+0x616362)
    for i,z in ipairs(rows) do
        k:box(17,-0.42,z,42,0.25,0.7,stone)
        for _,x in ipairs(columns) do pier(k,x,z) end
        if i<#rows then bays(k,z,1) end
        if i>1 then bays(k,z,-1) end
    end
    k:box(15,-3.75,64.81,65.6,1.49,0.09,navy)
    k:box(15,-2.96,64.81,65.6,0.11,0.09,gold)
    k:box(47.8,-3.75,51.4,0.09,1.49,26.8,navy)
    k:box(47.8,-2.96,51.4,0.09,0.11,26.8,gold)
    services(k)
    Paint.sheet(k,3.95,-4.489,33.52,1.46,35,M.concrete+0x335463)
    for s=-1,1,2 do Paint.sheet(k,3.95+s*0.73,-4.479,33.52,0.076,35,amber) end
    for z=28,33,0.8 do Paint.sheet(k,3.95,-4.468,z,1.31,0.44,white) end
    Paint.sheet(k,1.65,-4.477,16.75,4.6,1.46,M.concrete+0x335463)
    Paint.stroke(k,-4.466,0.15,white,{4,21,4,16.8,0,16.8})
    k:tri(-0.74,-4.452,16.8,0.29,-4.452,17.35,0.29,-4.452,16.25,white)
end

function Garage.lights(renderer)
    for _,z in ipairs(aisles) do
        for _,x in ipairs({0,10,20,30,39}) do
            if x<39 or z==52 then report(renderer,Ramp.x+x,-0.96,Ramp.z+z,9,0xe3f3ff,1.1,false,1.6) end
        end
    end
end

return Garage
