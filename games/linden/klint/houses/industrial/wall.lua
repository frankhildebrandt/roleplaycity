-- One elevation of a factory. The glass keeps the plane of the house, piers and fields stand out in front of it.
local M = require("games.linden.scenery.materials")
local Ageing = require("games.linden.klint.houses.industrial.ageing")
local Dice = require("games.linden.klint.houses.industrial.dice")
local Heads = require("games.linden.klint.houses.industrial.heads")
local Ironwork = require("games.linden.klint.houses.industrial.ironwork")
local Looks = require("games.linden.klint.houses.industrial.looks")
local Landings = require("games.linden.klint.houses.landings")
local Masonry = require("games.linden.klint.houses.masonry")
local Murals = require("games.linden.klint.houses.industrial.murals")
local Sashes = require("games.linden.klint.houses.industrial.sashes")
local Surface = require("games.linden.klint.houses.industrial.surface")
local Wall = {}
Wall.__index = Wall
local hollow = M.iron+0x141617

-- Two houses share a parcel in the middle of their tile, 34 centimetres apart. Their walls in between stay shallow,
-- and so do those of the small houses in the lanes. The way is that of a side wall as seen from the street.
local function open(b,way)
    return b.w>=18 or b.w==17.9 and ((b.x+24)%48-24)*way*b.facing>0
end

local function reach(b,look,way)
    return open(b,way) and look.depth or math.min(0.12,look.depth)
end

-- A lean wall leaves out undersides and ledges, a dark layer behind it closes the gaps. It serves from the second level
-- of detail on and between paired houses. Real rooms look out through their walls, so theirs stay closed nearby.
local function new(face,b,look,low,top,side,bays)
    local s = face.offset>0 and 1 or -1
    local detail,narrow,front = face.kit.detail,side and not open(b,s),not side and s>0
    local lean = detail==2 or not b.residents and (detail>0 or narrow)
    local depth,rest = side and reach(b,look,s) or look.depth,Looks.of(b).rest
    local left,right = -face.half,face.half
    if not side then left,right = left-reach(b,rest,-1),right+reach(b,rest,1) end
    return setmetatable({face=face,k=face.kit,b=b,look=look,z=face.offset,s=s,low=low,top=top,
        lean=lean,narrow=narrow,front=front,
        side=side,bays=bays,depth=depth,out=face.offset+s*depth,half=face.half,left=left,right=right,
        blank=look.mural and bays.floors-Murals.floors or bays.floors,
        seed=b.seed+math.floor(face.offset*19)+math.floor(low),head=not b.residents and look.head or "flat"},Wall)
end

-- The plane of the fields between two storeys.
function Wall:field()
    return self.z+self.s*self.depth*self.look.set
end

function Wall:bay(i) return (i-(self.bays.count+1)/2)*self.bays.gap end
function Wall:line(floor) return self.low+floor*self.bays.step end

function Wall:blind(floor,i)
    return not self.b.residents and Dice(self.seed,floor,i)<self.look.blind
end

function Wall:arched(floor)
    return self.head=="arch" or self.head=="top" and floor==self.bays.floors
end

-- The street front and the rear cover both corners. At a distance only the corners keep their sides.
function Wall:piers()
    local k,bays,high,middle = self.k,self.bays,self.top-self.low,(self.top+self.low)/2
    local color = self.look.pier
    for i=0,bays.count do
        local x = (i-bays.count/2)*bays.gap
        local left = i==0 and self.left or x-(bays.gap-bays.width)/2
        local right = i==bays.count and self.right or x+(bays.gap-bays.width)/2
        Surface.sheet(k,(left+right)/2,middle,self.out,right-left,high,Surface.shade(color,1.04),Surface.shade(color,0.86))
        for way,at in pairs({[-1]=left,[1]=right}) do
            local corner = at==self.left or at==self.right
            if corner and not self.side or not corner and k.detail<2 and not (self.narrow and self.lean) then
                Surface.flank(k,at,way,self.z,self.out,self.low,self.top,color)
            end
        end
    end
end

-- From the head of one window to the sill of the next one above it.
function Wall:spandrel(floor,i)
    local k,bays,look = self.k,self.bays,self.look
    local low = floor==0 and self.low or self:line(floor-0.5)+bays.height/2
    local high = floor==self.blank and self.top or self:line(floor+0.5)-bays.height/2
    local x,w,z = self:bay(i),bays.width,self:field()
    local color = Ageing.batch(look.field,self.seed,floor,i)
    Surface.sheet(k,x,(low+high)/2,z,w,high-low,color,Surface.shade(color,floor==self.blank and 0.84 or 0.78))
    if floor>0 then
        if self:arched(floor) then Heads.arch(self,x,low,w)
        elseif not self.lean then Surface.soffit(k,x-w/2,low,x+w/2,low,self.z,z,look.ring) end
    end
    if floor==self.blank or k.detail==2 and (look.shutter or not self.front) then return end
    local sill = z+self.s*0.07
    k:panel(x,high-0.07,sill,w,0.14,look.sill)
    if not self.lean then Surface.ledge(k,x-w/2,x+w/2,high,self.z,sill,look.sill) end
end

function Wall:window(floor,i,color)
    local x,y = self:bay(i),self:line(floor-0.5)
    local w,h = self.bays.width,self.bays.height
    if self:blind(floor,i) then
        return Surface.sheet(self.k,x,y,self.z+self.s*0.07,w,h,Masonry.infill,Surface.shade(Masonry.infill,0.9))
    end
    self.k:panel(x,y,self.z,w,h,color)
    if y<32 then Sashes.draw(self,x,y,w,h,floor,i) end
end

-- From afar the cornices of a cast-iron front join their fields to one strip.
function Wall:strip(floor)
    local bays,color = self.bays,self.look.field
    local low = floor==0 and self.low or self:line(floor-0.5)+bays.height/2
    local high = floor==bays.floors and self.top or self:line(floor+0.5)-bays.height/2
    Surface.sheet(self.k,(self.left+self.right)/2,(low+high)/2,self:field(),self.right-self.left,high-low,
        color,Surface.shade(color,0.8))
end

-- Far away the wall is a single layer in the same colours, with slots for the windows between its piers.
local function distant(face,look,bays,low,top,pane)
    face.color = look.pier
    local k,z,between = face.kit,face.offset,bays.step-bays.height
    local floors = bays.floors-(look.mural and Murals.floors or 0)
    face:row(low+floors*bays.step/2,floors*bays.step-between,bays.count,bays.gap,bays.width,function() return false end)
    for floor=1,floors do
        for i=1,bays.count do
            local x,y = (i-(bays.count+1)/2)*bays.gap,low+(floor-0.5)*bays.step
            if floor>1 then k:panel(x,y-bays.step/2,z,bays.width,between,look.field) end
            k:panel(x,y,z,bays.width,bays.height,pane(floor,i-(bays.count+1)/2))
        end
    end
    face:fill(top)
    if look.mural then Murals.draw(k,look.mural,z,2*face.half,low+floors*bays.step,top,look.pier) end
end

-- A course in front of the piers. The ones on the street and at the rear close both corners.
function Wall:band(y,height,more,color)
    local k,z,out = self.k,self.z,self.out+self.s*more
    local left,right = self.left,self.right
    if not self.side then left,right = left-math.min(more,0.05),right+math.min(more,0.05) end
    k:panel((left+right)/2,y,out,right-left,height,color)
    Surface.soffit(k,left,y-height/2,right,y-height/2,z,out,Surface.shade(color,0.8))
    if k.detail==2 then return end
    Surface.ledge(k,left,right,y+height/2,z,out,color)
    if self.side then return end
    Surface.flank(k,left,-1,z,out,y-height/2,y+height/2,color)
    Surface.flank(k,right,1,z,out,y-height/2,y+height/2,color)
end

-- The lowest band keeps the joint of the downpipe.
function Wall:bands(scheme)
    local look = self.look
    Masonry.band(self.face,self.side,3.8,0.17,0.12,0.25,0.14,scheme.frame)
    self:band(4.02,0.27,0.05,scheme.trim)
    self:band(self.top-0.19,0.33,0.11,look.sill)
    self:band(self.top-0.44,0.17,0.05,look.ring)
    if not look.belt then return end
    for floor=look.belt,self.bays.floors-1,look.belt do self:band(self:line(floor),0.3,0.06,look.sill) end
end

-- The glass colours come from the caller, which also names the panes that a real door replaces.
function Wall.draw(face,b,look,low,top,side,bays,pane,cuts)
    local k = face.kit
    if k.detail>2 then return distant(face,look,bays,low,top,pane) end
    local wall,scheme = new(face,b,look,low,top,side,bays),Masonry.scheme(b)
    if wall.lean then k:panel(0,(low+top)/2,face.offset-wall.s*0.03,2*face.half,top-low,hollow) end
    wall:piers()
    wall:bands(scheme)
    local strips = look.columns and k.detail==2
    for floor=0,wall.blank do
        if strips then wall:strip(floor) end
        for i=1,bays.count do
            local color = floor>0 and pane(floor,i-(bays.count+1)/2)
            if color and not (cuts and cuts[floor] and cuts[floor][i]) then wall:window(floor,i,color) end
            if not strips and not (cuts and cuts[floor+1] and cuts[floor+1][i]) then wall:spandrel(floor,i) end
        end
        if floor>0 then Landings.draw(face,b,floor,bays,wall:line(floor-0.5),side,scheme) end
    end
    if look.mural then Murals.draw(k,look.mural,wall.out,2*wall.half,wall:line(wall.blank),top,look.pier) end
    if look.columns then Ironwork.draw(wall) end
    Ageing.draw(wall,scheme)
    face.bottom = top
end

return Wall
