local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Decks = require("games.linden.klint.parking.decks")
local Garage = require("games.linden.klint.parking.garage")
local wheelstop = require("games.linden.klint.parking.wheelstop")
local Markings = {}
local ivory,amber = M.chalk+0xe6e1d0,M.chalk+0xf2bc42
local iron = M.iron+0x283335

-- The wheel stop sits behind the usable length of each space.
local function bay(k,x,z,width,accessible,distance)
    local r = width/2
    if accessible then
        Paint.sheet(k,x,0.008,z,1.7,1.7,M.chalk+0x316695)
        local mark = k:at(x,0.016,z)
        mark:post(-0.2,0,-0.56,0.135,0.009,ivory,nil,10)
        Paint.stroke(mark,0,0.107,ivory,{-0.23,-0.31,-0.17,0.1,0.29,0.1,0.5,0.51,0.67,0.46})
        Paint.sheet(mark,0.01,0,-0.14,0.39,0.1,ivory)
        for i=0,11 do
            local a = 0.62+i*0.32
            Paint.sheet(mark,-0.23+0.395*math.cos(a),0,0.28+0.395*math.sin(a),
                0.097,0.15,ivory,-math.deg(a))
        end
    end
    Paint.sheet(k,x-r,0.016,z,0.12,5.2,ivory)
    Paint.sheet(k,x,0.016,z+2.55,width,0.12,ivory)
    local stop = z+2.36
    if k.detail==0 then return wheelstop(k,x,stop,distance) end
    k:box(x,0.061,stop,1.57,0.122,0.19,iron)
    for s=-1,1,2 do k:box(x+s*0.49,0.065,stop,0.28,0.132,0.2,amber) end
end

-- The spaces nearest the entrance or lift see the most arrivals.
local function row(k,centre,z,n,width,nearest,hasAccessibleBay)
    for i=1,n do
        local x = centre+(i-(n+1)/2)*width
        bay(k,x,z,width,hasAccessibleBay and i==nearest,math.abs(i-nearest))
    end
    Paint.sheet(k,centre+n*width/2,0.016,z,0.12,5.2,ivory)
end

local function arrow(k,x,z)
    Paint.sheet(k,x,0.009,z,0.17,1.9,ivory)
    k:tri(x-0.66,0.009,z-0.44,x+0.66,0.009,z-0.44,x,0.009,z-1.42,ivory)
end

function Markings.entry(k,d)
    arrow(k,1.65,d-1.98)
    arrow(k:at(0,0,0,180),1.65,1.98-d)
    Paint.sheet(k,0,0.011,d-2.04,0.102,4.08,amber)
end

function Markings.lot(k,p)
    for s=-1,1,2 do
        local side = k:at(0,0,0,s*90)
        row(side,0,6.16,p.pairs,3.04,s==1 and 1 or p.pairs,true)
        Paint.sheet(side,0,0.008,10,3.04*p.pairs,1.9,M.chalk+0x75786f)
    end
end

-- Sweep the same eased profile as the tyres. The reverse face is the soffit.
local function strip(k,a,b,left,right,lift,color)
    local y,h = Decks.rise(a)+lift,Decks.rise(b)+lift
    k:tri(a,y,left,a,y,right,b,h,right,color)
    k:tri(a,y,left,b,h,right,b,h,left,color)
end

-- Merge the straight grade in close-up, keeping both easements and the distant meshes intact.
local function ramp(k)
    local a = -10
    while a<10 do
        local b = k.detail==0 and a==-8 and 8 or a+1
        strip(k,a,b,-16,-8.8,0,M.concrete+0x666762)
        strip(k,a,b,-8.8,-16,-0.18,M.concrete+0x8c8d87)
        if k.detail<2 then
            strip(k,a,b,-12.46,-12.34,0.011,amber)
            for _,z in ipairs({-15.56,-9.24}) do strip(k,a,b,z-0.05,z+0.05,0.012,ivory) end
        end
        a = b
    end
    if k.detail==0 then Garage.rampTracks(k) end
    if k.detail<2 then
        for _,v in ipairs({-15.73,-8.93}) do
            for i=-9,9,3 do
                local y = Decks.rise(i)+0.86
                k:box(i,y,v,0.15,0.4,0.085,iron)
                k:box(i,y,v,0.086,0.23,0.104,0x18ffbf44)
            end
        end
    end
    for _,v in ipairs({12,14}) do
        for _,h in ipairs({0.52,1}) do k:rod(6,h,v,12,h+Decks.pitch,v,0.042,iron) end
    end
end

function Markings.garage(k,p)
    for n=0,p.floors-1 do
        local level = k:at(0,n*Decks.pitch,0)
        if n<p.floors-1 then ramp(level) end
        if k.detail<2 then
            local back = level:at(0,0,0,180)
            if n==0 then
                row(back,0,5.87,8,2.65,4.5)
                for s=-1,1,2 do row(level,6.92*s,5.87,2,3.32,s==1 and 1 or 2,true) end
            else
                row(back,0,5.87,7,2.83,1)
                row(level,0,5.87,7,2.83,7)
            end
            Paint.sheet(level,0,0.008,9.58,31,1.92,M.chalk+0x778679)
            for i=-4,4 do Paint.sheet(level,i*0.81,0.012,9.58,0.36,1.74,ivory) end
            if n<p.floors-1 then arrow(level,-13.35,-4.82) end
            if n>0 then arrow(level,13.35,-4.82) end
            for s=-1,1,2 do
                local pipe = M.iron+0x943d2b
                local x = s*6.2
                level:rod(x,2.68,-8.72,x,2.68,8.52,0.068,pipe,6)
                level:rod(x,2.68,8.52,x,2.89,8.52,0.068,pipe,6)
                for z=-7.6,7.6,3.8 do
                    level:box(x,2.783,z,0.038,0.21,0.048,iron)
                    level:box(x,2.68,z,0.15,0.15,0.073,iron)
                end
                level:box(s*13.4,2.81,-11.8,2.4,0.14,0.31,iron)
                level:box(s*13.4,2.73,-11.8,2.3,0.03,0.24,0x18ffdfac)
            end
        end
    end
end

return Markings
