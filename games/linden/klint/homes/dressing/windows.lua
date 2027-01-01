local Finish = require("games.linden.klint.homes.finish")
local Kinds = require("games.linden.klint.homes.kinds")
local M = require("games.linden.scenery.materials")
local shade = require("games.linden.klint.homes.dressing.walls").shade
local P = require("games.linden.scenery.traces.paint")
local Walls = require("games.linden.klint.homes.walls")
local Windows = {}
local draw = {}
local brass,steel,radiator = M.lacquer+0xa98a55,M.iron+0x4b4f50,M.lacquer+0xe6e1d6
local sheets = {0xcfc8b4,0xc3bba5,0xd6d0bf}

-- Cloth in soft folds between two marks.
local function folds(k,from,to,low,high,color)
    local count = math.max(3,math.floor((to-from)/0.06+0.5))
    local w = (to-from)/count
    for i=1,count do
        local out = i%2==0
        k:box(from+(i-0.5)*w,(low+high)/2,out and 0.082 or 0.06,w+0.008,high-low,0.03,out and color or shade(color,-0.14))
    end
end

local function rod(k,o,y,color)
    k:rod(-o.left-0.04,y,0.07,o.right+0.04,y,0.07,0.014,color,6)
    for _,x in ipairs({-o.left-0.04,o.right+0.04}) do
        k:ball(x,y,0.07,0.026,color)
    end
    for _,x in ipairs({-o.half-0.04,o.half+0.04}) do k:box(x,y,0.035,0.022,0.03,0.07,color) end
end

-- Two panels beside the glass. Above furniture and radiators they end below the sill.
local function panels(k,o,dice,low,share)
    local color,top = o.cloth,math.min(o.high+0.12,o.clear-0.1)
    rod(k,o,top+0.03,o.class=="reich" and brass or steel)
    local inner = o.door and o.half or o.half*share
    if o.left>o.half+0.08 then folds(k,-o.left,-inner,low,top,color) end
    if o.right>o.half+0.08 then folds(k,inner,o.right,low,top,color) end
end

function draw.drapes(k,o,dice)
    panels(k,o,dice,o.floor and 0.03 or o.low-0.16,0.72-dice:between(0,0.24))
end

function draw.short(k,o,dice)
    panels(k,o,dice,o.low-0.1,0.6-dice:between(0,0.3))
end

function draw.roller(k,o,dice)
    local down = (o.high-o.low)*dice:between(0.18,0.55)
    k:rod(-o.half+0.05,o.high-0.07,-0.045,o.half-0.05,o.high-0.07,-0.045,0.028,shade(o.cloth,-0.1),6)
    k:box(0,o.high-0.06-down/2,-0.03,2*o.half-0.12,down,0.006,o.cloth)
    k:box(0,o.high-0.06-down,-0.03,2*o.half-0.12,0.03,0.014,shade(o.cloth,-0.25))
    k:rod(o.half-0.14,o.high-0.06-down,-0.028,o.half-0.14,o.high-0.25-down,-0.028,0.003,0xd8cfba,3)
end

-- Worn blinds hang askew and lack a slat here and there.
function draw.slats(k,o,dice)
    local w,pitch = 2*o.half-0.12,0.052
    local count = math.floor((o.high-o.low-0.12)*dice:between(0.35,0.95)/pitch)
    local poor = o.class=="slum"
    local color = poor and 0xb0a88f or 0xe2ddcf
    k:box(0,o.high-0.065,-0.04,w,0.04,0.04,shade(color,-0.12))
    for i=1,count do
        if not (poor and dice:chance(12)) then
            local y,lean = o.high-0.1-i*pitch,poor and i>count-4 and 0.05 or 0
            k:tri(-w/2,y-lean,-0.028,w/2,y+lean,-0.028,w/2,y+0.034+lean,-0.05,color)
            k:tri(-w/2,y-lean,-0.028,w/2,y+0.034+lean,-0.05,-w/2,y+0.034-lean,-0.05,color)
        end
    end
    for s=-1,1,2 do k:box(s*w*0.32,o.high-0.08-count*pitch/2,-0.026,0.012,count*pitch,0.003,shade(color,-0.25)) end
end

-- A bed sheet on four nails.
function draw.sheet(k,o,dice)
    local from,to = -o.half-0.05,o.half*dice:between(0.1,0.9)
    local count,top = 7,o.high+0.05
    local w = (to-from)/count
    for i=1,count do
        local sag = 0.05*math.sin(i/count*math.pi)
        k:box(from+(i-0.5)*w,(o.low-0.05+top-sag)/2,0.014+(i%2)*0.012,w+0.006,top-sag-o.low+0.05,0.012,i%2==0 and o.cloth or shade(o.cloth,-0.1))
    end
    for _,x in ipairs({from+0.04,to-0.04}) do k:box(x,top-0.03,0.03,0.02,0.02,0.02,steel) end
end

-- Old newspaper taped to the lower panes.
function draw.paper(k,o,dice)
    local cols,rows = math.max(2,math.floor(2*o.half/0.36)),2+dice:roll(2)
    for row=1,rows do
        for col=1,cols do
            local x,y = -o.half+(col-0.5)*2*o.half/cols,o.low+0.05+(row-0.5)*0.4
            if y+0.2<o.high and not dice:chance(14) then
                local turn,z = dice:between(-5,5),-0.055+col%2*0.004+row%2*0.008
                P.face(k,x,y,z,2*o.half/cols+0.05,0.44,dice:pick(sheets),turn)
                P.face(k,x,y+0.13,z+0.002,2*o.half/cols-0.08,0.06,0x6d685c,turn)
                P.face(k,x-0.04,y-0.06,z+0.002,2*o.half/cols-0.16,0.17,0xa39c8a,turn)
            end
        end
    end
end

-- A frame of moulded wood around the opening, as far as there is wall for it.
local function casing(k,o,trim)
    for s=-1,1,2 do
        local room = (s<0 and o.left or o.right)-o.half
        local w = math.min(0.075,room)
        if w>0.02 then k:box(s*(o.half+w/2),(o.low+o.high)/2,0.01,w,o.high-o.low,0.02,trim) end
    end
    if o.high+0.1<o.clear then
        k:box(0,o.high+0.045,0.012,2*o.half+0.15,0.09,0.024,trim)
        k:box(0,o.high+0.095,0.02,2*o.half+0.19,0.016,0.04,trim)
    end
    k:box(0,o.low-0.065,0.011,2*o.half+0.1,0.07,0.022,trim)
end

-- Ribs below the sill with a valve and two pipes into the floor.
local function heater(k,o)
    local w,high = math.min(1.3,2*o.half-0.1),math.min(0.56,o.low-0.24)
    if w<0.5 or high<0.3 then return end
    local count = math.floor(w/0.075)
    for i=1,count do k:box((i-(count+1)/2)*0.075,0.12+high/2,0.06,0.052,high,0.07,radiator) end
    for _,y in ipairs({0.17,0.07+high}) do k:box(0,y,0.06,count*0.075,0.045,0.05,radiator) end
    for s=-1,1,2 do k:rod(s*(count*0.0375+0.03),0,0.06,s*(count*0.0375+0.03),0.18,0.06,0.011,radiator,6) end
    k:box(count*0.0375+0.03,0.19,0.07,0.045,0.045,0.06,0xd9d4c8)
end

-- The wall between an opening and the next corner, door or window on both sides, at most the width of a curtain.
local function beside(places,side,o)
    local room,upright,width = places.room,side.upright,0.3
    local low,high = upright and room.z1 or room.x1,upright and room.z2 or room.x2
    local left,right = o.at-o.half-low,high-o.at-o.half
    local function keep(from,to,half)
        if to<=o.at-o.half+0.01 then left = math.min(left,(o.at-o.half-to)*(half and 0.5 or 1)) end
        if from>=o.at+o.half-0.01 then right = math.min(right,(from-o.at-o.half)*(half and 0.5 or 1)) end
    end
    for _,d in ipairs(side.taken) do keep(d.low,d.high) end
    for _,w in ipairs(side.windows) do keep(w.low,w.high,true) end
    return o.half+math.max(0,math.min(width,left)),o.half+math.max(0,math.min(width,right))
end

-- Whatever stands this close in front of the opening would end up in the cloth. Drapes beside a door only ask for that.
local function covered(places,side,o,low,high,deep,free)
    local middle,w = o.face+(side.nx+side.nz)*(deep/2+0.01),2*math.max(o.left,o.right)
    return not (free or places.open)(places,{x=side.upright and middle or o.at,z=side.upright and o.at or middle,
        w=side.upright and deep or w,d=side.upright and w or deep,low=low,high=high})
end

local function inside(places,list)
    local found = {}
    for _,side in ipairs(places.room.sides) do
        for _,o in ipairs(list) do
            local line,along = o.line or o.upright and o.x or o.z,o.at or o.upright and o.z or o.x
            if (o.upright or false)==(side.upright or false) and math.abs(line-side.at)<0.01 and along>side.low and along<side.high then
                found[#found+1] = {side=side,at=along,half=(o.wide or o.width)/2,source=o}
            end
        end
    end
    return found
end

local function outer(level,space,side,along)
    for _,e in ipairs(level.plan.walls) do
        if e.kind=="wall" and e.upright==(side.upright or false) and e.at==side.at and along>e.from and along<e.to then
            return not (Walls.indoor(e.a) and Walls.indoor(e.b)) and (e.a==space and -e.near or e.b==space and e.far)
        end
    end
end

local function place(places,entry,look,class)
    local level,side = places.level,entry.side
    local depth = outer(level,places.space,side,entry.at)
    if not depth then return end
    local o = {at=entry.at,half=entry.half,class=class,cloth=look.cloth,clear=level.clear}
    local out = side.nx+side.nz
    o.face = side.at+out*depth
    o.left,o.right = beside(places,side,o)
    if out<0 then o.left,o.right = o.right,o.left end
    if side.upright then o.left,o.right = o.right,o.left end
    return o,places:frame(side.upright and o.face or o.at,side.upright and o.at or o.face,side.yaw)
end

-- Casing, heating and something to draw in front of every window. Rooms of the house itself get no curtains.
function Windows.draw(places,look,class,dice)
    local level,space = places.level,places.space
    local _,_,trim = Finish.of(level.building,space)
    for _,entry in ipairs(inside(places,level.plan.openings)) do
        local o,k = place(places,entry,look,class)
        if o then
            o.low,o.high = entry.source.low-level.y,entry.source.high-level.y
            casing(k,o,trim)
            if o.low>0.5 and not covered(places,entry.side,o,0.05,o.low-0.1,0.14) then heater(k,o) end
            if not Kinds[space.kind].common and space.kind~="kitchen" then
                local kind = look.curtain
                local hung = kind=="drapes" or kind=="short" or kind=="sheet"
                if hung and (space.kind=="bath" or covered(places,entry.side,o,o.low-0.1,o.high,0.1)) then kind = "roller" end
                o.floor = o.low<0.5 or not covered(places,entry.side,o,0.05,o.low,0.1)
                draw[kind](k,o,dice)
            end
        end
    end
end

-- Drapes stand beside the glass doors to a balcony or a garden and leave the way free.
function Windows.doors(places,look,class,dice)
    for _,entry in ipairs(inside(places,places.level.plan.doors)) do
        local d = entry.source
        if d.style=="terrace" and (look.curtain=="drapes" or look.curtain=="short") then
            local o,k = place(places,entry,look,class)
            if o and math.max(o.left,o.right)>o.half+0.12 then
                o.low,o.high,o.door,o.floor = 0,d.height or 2.12,true,true
                if not covered(places,entry.side,o,0.05,o.high,0.1,places.free) then panels(k,o,dice,0.03,1) end
            end
        end
    end
end

return Windows
