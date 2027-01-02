local M = require("games.linden.scenery.materials")
local mexico = require("games.linden.klint.quarters.mexico")
local Masonry = require("games.linden.klint.oldtown.masonry")
local Paint = require("games.linden.scenery.traces.paint")
local Order = require("games.linden.klint.civic.order")
local Weather = require("games.linden.klint.civic.weather")
local windowBox = require("games.linden.klint.civic.window_box")
local gold,copper,steel = 0xcaa565,M.iron+0x74a290,M.iron+0x313842
local glass = M.glass+0x39464d
local limestone,granite = M.exterior(M.concrete)+0xd9d1c0,M.concrete+0x6f6b65
local verdigris,zinc = M.exterior(M.concrete)+0x7d9a86,M.iron+0xa5a89f
local Skyline = {}

-- Recess the upper bays behind the public floors so the entrances read clearly from the street. Piers part the windows,
-- a band of stone below every row carries the sills.
local function tower(k,s,w,d,h,rows,bays,pier)
    local cap,pitch,stone = 0.36,h/rows,s.ashlar or s.stone
    k:box(0,(h-cap)/2,0,w,h-cap,d,s.face)
    k:box(0,h-cap/2,0,w+0.9,cap,d+0.9,s.cap or s.trim)
    k:box(0,h-cap-0.3,0,w+0.5,0.6,d+0.5,stone)
    for j=1,rows do k:box(0,pitch*(j-0.785)-0.14,0,w+0.3,0.28,d+0.3,stone) end
    for i=0,3 do
        local face = k:at(0,0,0,90*i)
        local width,z = i%2==0 and w or d,(i%2==0 and d or w)/2
        for j=1,rows do Paint.face(face,0,pitch*(j-0.5),z+0.03,width-1.6,pitch*0.57,glass) end
        for j=1,bays-1 do
            Masonry.pier(face,(width-1.6)*(j/bays-0.5),(h-cap-0.6)/2,z,pier,h-cap-0.6,0.24,s.face)
        end
        if s.soot and k.detail<2 then
            Weather.wash(face,0,h-cap-0.61,z+0.012,width,1.5,s.soot,s.face)
            Weather.runs(face,0,pitch*(rows-0.785)-0.29,z+0.014,width,bays,pitch*0.55,i*5+rows,s.soot,s.face)
        end
    end
end

-- Window units that the offices added one by one. Each place names a side, a row and a bay.
local function coolers(k,w,d,h,rows,bays,places)
    if k.detail>1 then return end
    for _,p in ipairs(places) do
        local side,row,bay = unpack(p)
        local width,z = side%2==0 and w or d,(side%2==0 and d or w)/2
        local face = k:at(0,0,0,90*side)
        local x,y = (width-1.6)*((bay-0.5)/bays-0.5),h/rows*(row-0.785)+0.24
        face:box(x,y,z+0.27,0.72,0.46,0.5,zinc)
        Paint.face(face,x,y,z+0.526,0.6,0.34,0x3b4142)
    end
end

-- Rusticated stone between the windows and the door of the street storey, runoff below the sills and wet stone at the foot.
local function base(f,s,stone)
    if f.detail>1 then return end
    for side=-1,1,2 do
        Order.rustic(f,side*1.82,0.62,0.5,4.02,stone)
        for i=1,3 do Order.rustic(f,side*(1.4+i*4.025),1.28,0.5,4.02,stone) end
        Order.rustic(f,side*17.16,0.62,0.5,4.02,stone)
        Masonry.ledge(f,side*9.6,0.24,0,16,0.48,0.19,granite)
        Weather.wash(f,side*9.6,0.48,0.016,16,-0.42,s.soot,s.face)
        for i=1,5 do
            local x = side*(i*3.5-1.75)
            Weather.runs(f,x,8.98+0.91-0.06,0.016,2.3,3,1.3,i*3+side,s.soot,s.face)
            Weather.runs(f,x,4.5+0.85,0.016,2.3,2,0.7,i*5+side,s.soot,s.face)
        end
    end
end

local function clock(k)
    local sides = k.detail<2 and 64 or 28
    k:rod(0,0,0,0,0,0.21,2.52,steel,sides)
    k:rod(0,0,0.21,0,0,0.24,2.28,0x01ffe5ac,sides)
    if k.detail<3 then
        for i=1,12 do
            local x,y = math.sin(i*math.pi/6),math.cos(i*math.pi/6)
            k:rod(x*1.77,y*1.77,0.27,x*2.15,y*2.15,0.27,0.075,steel)
        end
        k:rod(0,0,0.3,-1.19,0.73,0.3,0.12,steel)
        k:rod(0,0,0.32,1.64,1.04,0.32,0.09,steel)
    end
end

-- Brick and limestone: pilasters in front of the piers, four engaged columns and a gable around the door, the clock above.
function Skyline.hall(k,s)
    local f = k:at(0,0,-s.d/2,180)
    Order.ledge(f,s.w,limestone,{-7,-3.5,3.5,7})
    for side=-1,1,2 do
        for _,x in ipairs({3.5,7}) do Order.column(f,side*x,limestone) end
        for _,x in ipairs({10.5,14}) do Order.pilaster(f,side*x,0.9,limestone) end
        Order.pilaster(f,side*16.96,1.08,limestone)
    end
    Order.entablature(k,s,limestone,copper)
    Order.gable(f:at(0,0,0.35),Order.head,8.1,2.5,limestone,M.exterior(M.brick)+0x7c3d32,s.face)
    base(f,s,limestone)
    Weather.wash(k:at(0,0,-s.d/2-0.21,180),0,Order.head+1,0.01,s.w,0.9,verdigris,limestone)
    tower(k:at(0,14,2),s,28,21,11.5,3,7,1.35)
    coolers(k:at(0,14,2),28,21,11.5,3,7,{{2,1,2},{2,2,6},{2,2,7},{1,2,3},{3,1,5},{0,3,2}})
    local bell = k:at(0,13.5,-11)
    tower(bell,s,9,8,24,5,3,1.4)
    bell:box(0,27.5,0,9,7,8,limestone)
    for i=0,3 do
        local side = bell:at(0,27.5,0,i*90)
        clock(side:at(0,0,i%2==0 and 4 or 4.5))
        bell:box(i%2==0 and -4.3 or 4.3,27.5,i<2 and -3.8 or 3.8,1.1,7,1.1,limestone)
        bell:box(i%2==0 and -4.5 or 4.5,32.1,i<2 and -4 or 4,0.8,1.3,0.8,limestone)
        if k.detail<2 then
            Weather.runs(side,0,3.2,i%2==0 and 4.012 or 4.512,7,5,2.8,i*3+1,verdigris,limestone)
        end
    end
    bell:box(0,31.2,0,10.4,0.52,9.4,copper)
    bell:post(0,31.45,0,5.1,7.3,copper,0.65,8)
    bell:post(0,38.75,0,0.18,s.h-52.25,gold,0.034)
    bell:ball(0,39.4,0,0.5,gold)
end

local function scales(k,size)
    k:rod(0,-1.4*size,0,0,1.46*size,0,0.09*size,gold)
    k:rod(-2*size,0.82*size,0,2*size,0.82*size,0,0.087*size,gold)
    k:box(0,-1.38*size,0,1.56*size,0.14*size,0.18*size,gold)
    for side=-1,1,2 do
        local x = 1.65*side*size
        for sign=-1,1,2 do k:rod(x,0.82*size,0,x+sign*0.82*size,-0.46*size,0,0.031*size,gold) end
        k:post(x,-0.79*size,0,0.23*size,0.34*size,gold,0.88*size,16)
    end
end

-- A limestone temple front: eight engaged columns over two storeys on a rusticated base, and a gable across all of them.
function Skyline.court(k,s)
    local roof = 14
    tower(k:at(0,roof,-3),s,30,22,20,5,8,1.5)
    tower(k:at(0,34,-3),s,20,16,s.h-34,4,5,1.5)
    coolers(k:at(0,roof,-3),30,22,20,5,8,{{0,1,2},{0,2,7},{1,2,3},{1,3,3},{3,1,6},{3,4,2}})
    local f = k:at(0,0,s.d/2)
    Order.ledge(f,s.w,limestone,{-14,-10.5,-7,-3.5,3.5,7,10.5,14})
    for side=-1,1,2 do
        for i=1,4 do Order.column(f,side*i*3.5,limestone) end
        Order.pilaster(f,side*16.96,1.08,limestone)
    end
    Order.entablature(k,s,limestone,limestone)
    Order.gable(f:at(0,0,0.35),Order.head,15.6,4.1,limestone,M.exterior(M.concrete)+0x9f9786,s.face)
    base(f,s,limestone)
    scales(f:at(0,15.9,1.45),0.86)
    if k.detail<2 then
        for side=-1,1,2 do
            Weather.streak(f,side*1.5,14.75,1.283,0.5,0.66,verdigris,M.exterior(M.concrete)+0x9f9786)
        end
        scales(k:at(1,7,-14.05),0.64)
        scales(k:at(8,11.6,-1.97),0.5)
    end
end

function Skyline.shelter(k,s)
    tower(k:at(0,9,-0.46),s,s.w-0.8,s.d-2,s.h-9,5,5,0.6)
    local f = k:at(0,0,s.d/2)
    if k.detail<=1 then
        mexico[s.address](f,s)
        local sun = f:at(0,4.27,0.47)
        for i=0,15 do
            local a = i*math.pi/8
            sun:rod(0.52*math.cos(a),0.52*math.sin(a),0,0.76*math.cos(a),0.76*math.sin(a),0,0.052,gold)
        end
        sun:rod(0,0,-0.23,0,0,0.08,0.48,0xffbb29,24)
    end
    f:box(0,8.69,0.24,s.w+0.02,0.36,0.68,s.trim)
    for i=-3,3 do
        local x = i*2.26
        windowBox(f:at(x,5.432,0.48),i)
    end
    for side=-1,1,2 do
        local x = side*1.85
        f:box(x,1.53,0.037,0.38,2.98,0.17,s.trim)
        for i=1,8 do f:box(x,i*0.33,0.15,0.19,0.19,0.073,i%2==0 and 0xffba24 or 0xfff1de) end
    end
end

return Skyline
