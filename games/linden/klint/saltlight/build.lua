local Frame = require("games.linden.scenery.city.frame")
local Build = {}
Build.__index = Build
local tile,horizon = 48,{x=0,z=0}
local floor,cos,sin = math.floor,math.cos,math.sin

local function key(x,z)
    return floor(x/tile+0.5)+65536*floor(z/tile+0.5)
end

local function framed(x,y,z,yaw)
    return {x=x,y=y,z=z,yaw=yaw,c=cos(yaw),s=sin(yaw)}
end

-- Collects what is drawn, what is solid and what shines in one place, so all three share their measures. A part belongs
-- to the tile of its middle.
function Build.new(x,y,z,yaw)
    return setmetatable({frame=framed(x,y,z,yaw),parts={},solids={},lamps={}},Build)
end

-- A part of the site with its own origin and turn in degrees. It collects into the same lists.
function Build:at(u,y,v,degrees)
    local x,z = self:point(u,v)
    local frame = framed(x,self.frame.y+y,z,self.frame.yaw+math.rad(degrees or 0))
    return setmetatable({frame=frame,parts=self.parts,solids=self.solids,lamps=self.lamps},Build)
end

function Build:point(u,v)
    local f = self.frame
    return f.x+u*f.c+v*f.s,f.z+v*f.c-u*f.s
end

local function put(lists,x,z,item)
    local id = key(x,z)
    lists[id] = lists[id] or {}
    table.insert(lists[id],item)
end

-- Draw with the kit of this frame. "far" is the last level of detail that shows the part.
function Build:draw(u,v,far,draw)
    local x,z = self:point(u,v)
    put(self.parts,x,z,{frame=self.frame,far=far or 3,draw=draw})
end

-- All boxes name their sides: u from west to east, v from north to south and y from bottom to top.
function Build:box(u1,u2,v1,v2,y1,y2,color,far)
    local u,v,y = (u1+u2)/2,(v1+v2)/2,(y1+y2)/2
    self:draw(u,v,far,function(k) k:box(u,y,v,u2-u1,y2-y1,v2-v1,color) end)
end

-- Somebody whose feet are no more than "step" below the top walks up onto the box.
function Build:solid(u1,u2,v1,v2,y1,y2,step)
    local f,x,z = self.frame,self:point((u1+u2)/2,(v1+v2)/2)
    local box = {x=x,y=f.y+y1,z=z,w=u2-u1,d=v2-v1,h=y2-y1,cos=f.c,sin=f.s,volume=true,step=step}
    local a,b = math.abs(f.c),math.abs(f.s)
    local rx,rz = (box.w*a+box.d*b)/2,(box.w*b+box.d*a)/2
    for i=floor((x-rx)/tile+0.5),floor((x+rx)/tile+0.5) do
        for j=floor((z-rz)/tile+0.5),floor((z+rz)/tile+0.5) do put(self.solids,i*tile,j*tile,box) end
    end
end

function Build:wall(u1,u2,v1,v2,y1,y2,color,far)
    self:box(u1,u2,v1,v2,y1,y2,color,far)
    self:solid(u1,u2,v1,v2,y1,y2)
end

-- A lamp burns after dusk, one with "always" all day. Only a "mast" counts as a street lamp, which reaches much farther.
function Build:light(u,y,v,radius,color,power,always,mast)
    local x,z = self:point(u,v)
    put(self.lamps,x,z,{x=x,y=self.frame.y+y,z=z,radius=radius,color=color,power=power,always=always,mast=mast or false})
end

function Build:populate(cell)
    for _,box in ipairs(self.solids[key(cell.x,cell.z)] or {}) do cell.solids[#cell.solids+1] = box end
end

function Build:render(g,cell,detail)
    local base,kits = detail==3 and horizon or cell,{}
    for _,p in ipairs(self.parts[key(cell.x,cell.z)] or {}) do
        if detail<=p.far then
            kits[p.frame] = kits[p.frame] or Frame.new(g,base,p.frame,detail)
            p.draw(kits[p.frame])
        end
    end
end

function Build:shine(renderer,cell,power)
    for _,l in ipairs(self.lamps[key(cell.x,cell.z)] or {}) do
        local strength = l.always and 1 or power
        if strength>0 then renderer:light(l.x,l.y,l.z,l.radius,l.color,l.power*strength,l.mast) end
    end
end

return Build
