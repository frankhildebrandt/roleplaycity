local M = require("games.linden.scenery.materials")
local Rooms = require("games.linden.klint.window_rooms")
local Wall = require("games.linden.scenery.buildings.wall")
local Paint = require("games.linden.scenery.traces.paint")
local Masonry = require("games.linden.klint.oldtown.masonry")
local relief = 0.232
local iron,shade = M.iron+0x2d3230,M.iron+0x353639
local panes = {0x334447,0x405257,0x4e5757,0x293639,0x354549,0x41494b}

-- From afar only the dark bars remain of a sash.
local function sash(k,x,y,z,w,h,p,seed,clear)
    local top = y+h/2
    Paint.face(k,x,y+(p.sash=="double" and 0 or 0.38),z+0.069,w,0.091,p.frame)
    if p.sash=="factory" then
        for s=-1,1,2 do Paint.face(k,x+s*w/6,y,z+0.064,0.084,h,p.frame) end
    elseif p.sash=="cross" then
        Paint.face(k,x,y,z+0.064,0.082,h,p.frame)
    end
    if k.detail>1 then return end
    Paint.face(k,x,top+0.064,z+0.071,w+0.23,0.154,p.trim)
    if k.detail==1 then return end
    if p.sash=="factory" then Paint.face(k,x,y-0.31,z+0.069,w,0.071,p.frame) end
    if p.sash=="double" and seed%7==0 then
        local wood = M.exterior(M.planks)+0x645344
        Paint.face(k,x,y-0.37,z+0.09,w+0.18,0.19,wood,11)
        Paint.face(k,x,y-0.63,z+0.098,w+0.19,0.21,wood,-6)
    elseif seed%17==0 and clear then
        k:box(x,y-h/2+0.21,z+0.21,0.94,0.47,0.49,M.iron+0x9a9381)
        for i=-1,1 do Paint.face(k,x,y-h/2+0.19+i*0.095,z+0.463,0.78,0.048,iron) end
    elseif seed%13==0 then
        Paint.face(k,x,top-h*0.2,z+0.021,w,h*0.4,M.iron+0x716756)
    end
end

-- The sills of one storey. Wide steel bays share a ledge below and a shadow above, narrow windows a course.
local function courses(k,y,z,span,p)
    local sill = y-p.height/2-0.087
    if p.width>=0.7 then
        Masonry.ledge(k,0,sill,z,span,0.17,0.148,p.trim)
        Paint.face(k,0,y+p.height/2+0.132,z+0.042,span,0.265,shade)
    else
        Paint.face(k,0,sill,z+0.059,span,0.16,p.trim)
    end
end

-- Plain walls get a hood above each window and a sill that stands out below it. The roof shelters the top storey.
local function hoods(k,x,y,z,w,p,top)
    if p.sash=="double" and not top then Masonry.ledge(k,x,y+p.height/2+0.2,z,w+0.44,0.15,0.19,p.trim) end
    if k.detail==0 then Masonry.ledge(k,x,y-p.height/2-0.087,z,w+0.39,0.18,0.21,p.trim) end
end

local function piers(k,b,p,z,span,n,front)
    local step,h = span/n,b.h-4
    local corner,wide = Masonry.corner(span,0.36,relief)
    for j=0,n do
        local x,width = (j-n/2)*step,math.min(0.52,step*(1-p.width)-0.17)
        if j==0 or j==n then x,width = j==0 and -corner or corner,wide end
        Masonry.pier(k,x,4+h/2,z,width,h,relief,p.pier)
        if k.detail==0 or k.detail==1 and front then
            Paint.face(k,x,4.27,z+0.238,width,0.35,p.trim)
            Paint.face(k,x,b.h-0.44,z+0.238,width,0.29,p.trim)
        end
    end
end

-- Deep full-height masonry piers separate the steel bays. Sills wrap the side streets too.
return function(k,b,color,p,span,z,front)
    local wall = Wall.new(k,span,z,color)
    local near,whole = k.detail < 2,k.detail < 3
    local n = math.max(2,math.floor(span/(whole and p.pitch or 4.7)))
    local step = span/n
    local w,h = step*p.width,p.height
    local bay, width
    if front and p.fixture=="bay" then bay, width = Masonry.bay(b) end
    local key = b.seed+math.floor(span*7)
    local plan = whole and Rooms.plan(b)
    local function storey(i,y)
        local rooms = {}
        wall:row(y,h,n,step,w,function(_,col)
            local id = key+i*11+math.floor(col+n/2)*5
            if plan then return Rooms.tint(plan, id + (front and 37 or 0), rooms) end
            return (id%9<2 and M.lit or M.glass)+panes[id%#panes+1]
        end)
    end
    if whole then wall.color = p.base end
    if k.detail > 2 then storey(1,1.97) end
    if whole then wall:fill(3.88) end
    wall.color = color
    for i=2,b.floors do
        local y = 5.52+(i-2)*3.1
        storey(i,y)
        if whole then courses(k,y,z,span,p) end
        for j=1,whole and n or 0 do
            local x = (j-(n+1)/2)*step
            local clear = not bay or math.abs(x-bay) >= width/2+0.47
            sash(k,x,y,z,w,h,p,key+i*11+j*5,clear)
            if p.width<0.7 and clear then hoods(k,x,y,z,w,p,i==b.floors) end
        end
    end
    wall:fill(b.h)
    if whole and p.sash~="double" then piers(k,b,p,z,span,n,front) end
end
