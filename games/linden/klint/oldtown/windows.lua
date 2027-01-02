local M = require("games.linden.scenery.materials")
local Rooms = require("games.linden.klint.window_rooms")
local Wall = require("games.linden.scenery.buildings.wall")
local Paint = require("games.linden.scenery.traces.paint")
local Age = require("games.linden.klint.oldtown.age")
local Bay = require("games.linden.klint.oldtown.bay")
local Lintels = require("games.linden.klint.oldtown.lintels")
local Masonry = require("games.linden.klint.oldtown.masonry")
local Storeys = require("games.linden.klint.oldtown.storeys")
local relief = 0.232
local iron,shade = M.iron+0x2d3230,M.iron+0x353639
local wood = M.exterior(M.planks)+0x645344
local infill = M.exterior(M.brick)+0x5f4d44
local panes = {0x334447,0x405257,0x4e5757,0x293639,0x354549,0x41494b}

-- Neighbouring windows must not draw neighbouring numbers, or their belongings line up in columns.
local function scatter(id)
    return (id*id*47+id*101)%65521
end

-- From afar only the dark bars remain of a sash.
local function sash(k,x,y,z,w,h,p)
    Paint.face(k,x,y+(p.sash=="double" and 0 or 0.38),z+0.069,w,0.091,p.frame)
    if p.sash=="factory" then
        for s=-1,1,2 do Paint.face(k,x+s*w/6,y,z+0.064,0.084,h,p.frame) end
    elseif p.sash=="cross" then
        Paint.face(k,x,y,z+0.064,0.082,h,p.frame)
    end
end

-- What the people behind a window have added to it: boards, an air conditioner or a drawn blind.
local function belongings(k,x,y,z,w,h,p,seed,clear)
    local low,top = y-h/2,y+h/2
    if p.sash=="factory" then Paint.face(k,x,y-0.31,z+0.069,w,0.071,p.frame) end
    if p.boarded and seed%4==0 then
        Paint.face(k,x,y-0.37,z+0.09,w+0.18,0.19,wood,11)
        Paint.face(k,x,y-0.63,z+0.098,w+0.19,0.21,wood,-6)
    elseif seed%p.cooling==0 and clear then
        k:box(x,low+0.21,z+0.21,0.94,0.47,0.49,M.iron+0x9a9381)
        for i=-1,1 do Paint.face(k,x,low+0.19+i*0.095,z+0.463,0.78,0.048,iron) end
        Age.runs(k,x,low-0.16,z,0.5,seed)
    elseif seed%13==0 then
        Paint.face(k,x,top-h*0.2,z+0.021,w,h*0.4,M.iron+0x716756)
    end
end

-- Party walls and back yards got the cheapest masonry: one plain course above and below each row.
local function plain(k,y,z,h,span,p)
    Paint.face(k,0,y-h/2-0.08,z+0.059,span,0.16,p.trim)
    if k.detail<2 then Paint.face(k,0,y+h/2+0.1,z+0.042,span,0.2,p.party-0x0f0f0f) end
end

-- Wide steel bays share a ledge below and a shadow above.
local function courses(k,y,z,h,span,p)
    Masonry.ledge(k,0,y-h/2-0.087,z,span,0.17,0.148,p.trim)
    Paint.face(k,0,y+h/2+0.132,z+0.042,span,0.265,shade)
end

-- Louvred shutters fold back against the wall beside the window.
local function shutters(k,x,y,z,w,h,gap,color)
    local wide = math.min(w*0.46,gap/2-0.05)
    for s=-1,1,2 do
        local u = x+s*(w+wide)/2
        Paint.face(k,u,y,z+0.055,wide,h+0.06,color)
        if k.detail==0 then
            for i=-1,1,2 do Paint.face(k,u,y+i*h*0.235,z+0.061,wide-0.14,h*0.4,color-0x0c0c0c) end
        end
    end
end

-- Lintel, sill and woodwork of a single window in the front.
local function dress(k,x,y,z,w,h,step,p,seed)
    Lintels[p.lintel](k,x,y+h/2,z,w,p)
    if p.shutters then shutters(k,x,y,z,w,h,step-w,p.paint) end
    if k.detail>0 then return end
    Masonry.ledge(k,x,y-h/2-0.087,z,w+0.3,0.16,0.2,p.trim)
    if seed%5<2 then Age.runs(k,x,y-h/2-0.17,z,w,seed) end
end

-- Only the front has a pier between each pair of bays. All other walls keep those at their corners.
local function piers(k,b,p,z,span,n,front)
    local step,h = span/n,b.h-4
    local corner,wide = Masonry.corner(span,0.36,relief)
    for j=0,n,front and 1 or n do
        local x,width = (j-n/2)*step,math.min(0.52,step*(1-p.width)-0.17)
        if j==0 or j==n then x,width = j==0 and -corner or corner,wide end
        Masonry.pier(k,x,4+h/2,z,width,h,relief,p.pier)
        if front and k.detail<2 then
            Paint.face(k,x,4.27,z+0.238,width,0.35,p.trim)
            Paint.face(k,x,b.h-0.44,z+0.238,width,0.29,p.trim)
        end
    end
end

-- The street side carries the ornament of the house. Every elevation has the same rows of rooms.
return function(k,b,color,p,span,z,front)
    local wall = Wall.new(k,span,z,color)
    local near,whole = k.detail < 2,k.detail < 3
    local n = math.max(2,math.floor(span/(whole and p.pitch or 4.7)))
    local step = span/n
    local w,wide = step*p.width,p.width>=0.7
    local bay, width
    if front and p.fixture=="bay" then bay, width = Bay.place(b) end
    local closed = not front and n>2 and p.closed
    local key = b.seed+math.floor(span*7)
    local plan = whole and Rooms.plan(b)
    local function storey(i,y,h)
        local rooms = {}
        wall:row(y,h,n,step,w,function(_,col)
            if closed and whole and i>1 and math.floor(col+(n+1)/2+0.5)==closed then return infill end
            local id = key+i*11+math.floor(col+n/2)*5
            if plan then return Rooms.tint(plan, id + (front and 37 or 0), rooms) end
            return (id%9<2 and M.lit or M.glass)+panes[id%#panes+1]
        end)
    end
    if whole then wall.color = p.base end
    if k.detail > 2 then storey(1,1.97,p.height) end
    if whole then wall:fill(3.88) end
    wall.color = color
    for i=2,b.floors do
        local y,h = Storeys.window(b,p,i)
        storey(i,y,h)
        if whole then
            if not front then plain(k,y,z,h,span,p)
            elseif wide then courses(k,y,z,h,span,p)
            elseif k.detail>0 then Paint.face(k,0,y-h/2-0.087,z+0.059,span,0.16,p.trim) end
        end
        for j=1,whole and n or 0 do
            local x = (j-(n+1)/2)*step
            local clear = not bay or math.abs(x-bay) >= (width+w)/2+0.1
            local id = scatter(key+i*11+j*5)
            if j~=closed then
                sash(k,x,y,z,w,h,p)
                if k.detail==0 then belongings(k,x,y,z,w,h,p,id,clear) end
            end
            if front and not wide and clear then dress(k,x,y,z,w,h,step,p,id) end
        end
    end
    wall:fill(b.h)
    if whole and p.sash~="double" then piers(k,b,p,z,span,n,front) end
    if near and front and b.floors>2 and b.seed%7==0 then Age.patch(k,b,p,z) end
end
