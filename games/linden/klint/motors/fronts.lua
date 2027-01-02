local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local steel,iron = M.iron+0x718082,M.iron+0x31383c
local Fronts = {}

-- Retain the old foundry's three raised lanterns and its exposed steelwork.
local function lantern(k,x,z)
    k:box(x,7.57,z,10.42,1.58,4.76,M.glass+0x65818b)
    k:box(x,8.47,z,11.06,0.27,5.25,steel)
    if k.detail>1 then return end
    for i=-4,4 do k:box(x+i*1.29,7.55,z,0.118,1.62,4.87,iron) end
    for s=-1,1,2 do
        for i=-3,3 do
            k:rod(x+(i-0.5)*1.29,7.55-(-1)^i*0.73,z+2.42*s,
                x+(i+0.5)*1.29,7.55+(-1)^i*0.73,z+2.42*s,0.072,iron)
        end
    end
end

function Fronts.salvage(b,p)
    for i=-1,1 do b:part(lantern,i*13,p.front-4.1) end
end

function Fronts.recovery(b,p)
    for s=-1,1,2 do
        local x = s*17
        b:box(x,4.71,p.front+3.13,10.56,0.32,6.46,p.paint)
        b:box(x,4.65,p.front+6.37,10.6,0.126,0.055,p.ink)
        for t=-1,1,2 do b:wall(x+t*5,2.3,p.front+5.88,0.27,4.6,0.27,steel) end
        b:box(x,4.52,p.front+4.5,4.31,0.087,0.3,0x18ffdfa3)
        b:light(x,4.37,p.front+4.5,7.3,p.light,1.23)
    end
end

function Fronts.new(b,p)
    b:box(0,6.89,p.front+2.7,51.25,0.38,6.6,0xe6e1d6)
    b:box(0,6.87,p.front+6.04,51.27,0.088,0.09,0x01ffe0ae)
    for s=-1,1,2 do
        b:wall(s*23.1,3.35,p.front+5,0.38,6.7,0.52,steel)
        b:wall(s*11.7,3.35,p.front+5,0.38,6.7,0.52,steel)
    end
    for i=-6,6 do b:box(i*4,6.62,p.front+3.26,0.18,0.19,5.37,steel,2) end
end

local function fascia(k,x,z,kind,color)
    if k.detail>1 then return end
    local tuner = kind=="tuner"
    local n = tuner and 1 or 2
    for s=-1,1,2 do
        local u = 22.05*s
        for i=-n,n do
            local tint = tuner and (i==1 and 0x01ff5478 or 0x01000000+color) or color
            Paint.face(k,u+i*0.56,2.56,z+0.169,0.21,2.24,tint,-22)
        end
        k:box(s*17,4.75,z+0.2,6.43,0.13,0.128,color)
    end
end

function Fronts.tires(b,p)
    b:part(fascia,0,p.front,p.kind,p.ink)
end
Fronts.tuner = Fronts.tires

-- A steel lean-to keeps the machines on the forecourt dry.
function Fronts.cycles(b,p)
    for s=-1,1,2 do
        local x = s*7.6
        b:box(x,3.8,p.front+1.7,12.3,0.16,3.3,iron)
        b:box(x,3.74,p.front+3.33,12.32,0.24,0.09,p.ink)
        for t=-1,1,2 do b:wall(x+t*5.9,1.87,p.front+3.1,0.16,3.74,0.16,steel) end
        b:box(x,3.7,p.front+1.9,8.2,0.05,0.16,0x18fff0d0)
        b:light(x,3.5,p.front+1.9,7,p.light,1.05)
    end
end

-- A row of slim columns carries the porch and leaves the name and the gates in view.
function Fronts.classic(b,p)
    b:box(0,6.92,p.front+1.9,48.6,0.34,4.2,p.paint)
    b:box(0,6.9,p.front+4.02,48.62,0.09,0.07,p.ink)
    for _,u in ipairs({7.4,12.9,21.4}) do
        for s=-1,1,2 do
            b:part(Fronts.column,s*u,p.front+3.6,p.ink)
            b:solid(s*u,3.4,p.front+3.6,0.5,6.8,0.5)
        end
    end
    for i=-4,4 do b:box(i*5,6.72,p.front+2.1,0.6,0.05,0.6,0x18fff0d0) end
end

function Fronts.column(k,x,z,ink)
    k:post(x,0,z,0.27,0.3,ink,0.25,16)
    k:post(x,0.3,z,0.17,6.2,0xf2ead8,0.14,16)
    k:post(x,6.4,z,0.15,0.36,ink,0.3,16)
end

return Fronts
