local Doors = require("games.linden.klint.homes.doors")
local Finish = require("games.linden.klint.homes.finish")
local Flight = require("games.linden.klint.homes.flight")
local Furnish = require("games.linden.klint.homes.furnish")
local inset = require("games.linden.klint.homes.inset")
local Kinds = require("games.linden.klint.homes.kinds")
local M = require("games.linden.scenery.materials")
local Stairs = require("games.linden.klint.homes.stairs")
local Walls = require("games.linden.klint.homes.walls")
local Level = {Doors=Doors}
Level.__index = Level
local frame,glass,enamel = 0xe9e3d6,M.pane+0xe4eef0,M.lacquer+0x2b3a3d

function Level:part(x,y,z,w,h,d,color)
    if self.parts then self.parts[#self.parts+1] = {x,y,z,w,h,d,color} end
end

-- Colliders carry their own height, so storeys above and below never block each other.
function Level:solid(x,y,z,w,h,d)
    if self.parts or w<=0 or h<=0 or d<=0 then return end
    local b = self.building
    local px,pz = b:point(x,z)
    local c,s = math.abs(b.cos),math.abs(b.sin)
    self.solids[#self.solids+1] = {x=px,y=b.y+y,z=pz,w=w,h=h,d=d,cos=b.cos,sin=b.sin,volume=true,
        rx=(c*w+s*d)/2,rz=(s*w+c*d)/2}
end

local function onto(self,e,from,to,low,high,near,far,method,color)
    if to-from<0.005 or high-low<0.005 then return end
    local along,across = (from+to)/2,e.at+(near+far)/2
    if method=="solid" then
        if e.upright then self:solid(across,low,along,far-near,high-low,to-from)
        else self:solid(along,low,across,to-from,high-low,far-near) end
    elseif e.upright then self:part(across,(low+high)/2,along,far-near,high-low,to-from,color)
    else self:part(along,(low+high)/2,across,to-from,high-low,far-near,color) end
end

-- Each half of a partition shows the finish of its own room, and a skirting board where it meets the floor.
local function masonry(self,e,from,to,low,high,floor)
    for i,space in pairs({e.a or false,e.b or false}) do
        local kind = space and Kinds[space.kind]
        if kind and not kind.outdoor and not kind.closed then
            local _,wall,trim,dado = Finish.of(self.building,space)
            local near,far = e.near,e.far
            if e.near<0 and e.far>0 then
                if i==1 then far=0 else near=0 end
            end
            onto(self,e,from,to,low,high,near,far,"part",wall)
            if floor then
                local face = i==1 and e.near or e.far
                local function strip(bottom,above,thick,color)
                    onto(self,e,from,to,bottom,above,face-(i==1 and thick or 0),face+(i==1 and 0 or thick),"part",color)
                end
                strip(low,low+0.09,0.014,trim)
                if dado then
                    strip(low+0.09,math.min(high,low+1.18),0.005,dado)
                    strip(low+1.18,math.min(high,low+1.21),0.009,trim)
                end
            end
        end
    end
end

local function pane(self,e,o)
    local middle = e.near<0 and e.near+0.1 or e.far-0.1
    if e.near<0 and e.far>0 then middle = 0 end
    onto(self,e,o.from,o.to,o.low,o.high,middle-0.01,middle+0.01,"part",glass)
    local sash = self.building.sash
    local frame = sash or frame
    for i,edge in ipairs({{o.from,o.from+0.05},{o.to-0.05,o.to},{(o.from+o.to)/2-0.02,(o.from+o.to)/2+0.02}}) do
        if i<3 or not sash then onto(self,e,edge[1],edge[2],o.low,o.high,middle-0.03,middle+0.03,"part",frame) end
    end
    onto(self,e,o.from,o.to,o.low-0.03,o.low+0.03,math.min(e.near,middle)-(e.near<0 and 0.05 or 0),
        math.max(e.far,middle)+(e.far>0 and 0.05 or 0),"part",frame)
    onto(self,e,o.from,o.to,o.high-0.05,o.high,middle-0.03,middle+0.03,"part",frame)
end

local function openings(self,e)
    local list,plan = {},self.plan
    for _,d in ipairs(plan.doors) do
        local inside,along = Walls.holds(e,d)
        if inside then
            local half = (d.wide or d.width)/2
            d.near,d.far = e.near,e.far
            d.outer = not (Walls.indoor(e.a) and Walls.indoor(e.b))
            d.corner = d.hinge or (along-e.from<e.to-along and -1 or 1)
            list[#list+1] = {from=along-half,to=along+half,low=self.y,high=self.y+(d.height or Doors.height),door=d}
        end
    end
    for _,o in ipairs(plan.openings) do
        local inside,along = Walls.holds(e,o)
        if inside then list[#list+1] = {from=along-o.width/2,to=along+o.width/2,low=o.low,high=o.high} end
    end
    table.sort(list,function(p,q) return p.from<q.from end)
    return list
end

local function wall(self,e)
    local top = self.y+self.clear
    for _,space in ipairs({e.a or e.b,e.b or e.a}) do
        if space.kind=="stair" and self.rising then top = math.max(top,self.rising) end
    end
    local at,barrier = e.from,e.from
    for _,o in ipairs(openings(self,e)) do
        masonry(self,e,at,o.from,self.y,top,true)
        masonry(self,e,o.from,o.to,o.high,top)
        if o.door then
            onto(self,e,barrier,o.from,self.y,top,e.near,e.far,"solid")
            onto(self,e,o.from,o.to,o.high,top,e.near,e.far,"solid")
            barrier = o.to
            local side = ((o.door.wide or 0)-o.door.width)/2
            if side>0.05 then
                for _,span in ipairs({{o.from,o.from+side},{o.to-side,o.to}}) do
                    pane(self,e,{from=span[1],to=span[2],low=self.y,high=o.high})
                    onto(self,e,span[1],span[2],self.y,o.high,e.near,e.far,"solid")
                end
            end
        else
            masonry(self,e,o.from,o.to,self.y,o.low,true)
            pane(self,e,o)
        end
        at = o.to
    end
    masonry(self,e,at,e.to,self.y,top,true)
    onto(self,e,barrier,e.to,self.y,top,e.near,e.far,"solid")
end

-- A railing reaches the knee of whoever climbs beside it, so outer stairs need it over the full flight.
local function rail(self,e)
    local top = self.y+1.1
    for _,space in ipairs({e.a or e.b,e.b or e.a}) do
        if space.kind=="landing" and self.rising then top = self.rising+1.1 end
    end
    for _,o in ipairs(openings(self,e)) do
        if o.door then
            onto(self,e,e.from,o.from,self.y,top,e.near,e.far,"solid")
            onto(self,e,o.to,e.to,self.y,top,e.near,e.far,"solid")
            return
        end
    end
    if self.plan.level>0 or self.building.fenced then onto(self,e,e.from,e.to,self.y,top,e.near,e.far,"solid") end
end

local function decks(self,space)
    local kind = Kinds[space.kind]
    local x,z,w,d = (space.x1+space.x2)/2,(space.z1+space.z2)/2,space.x2-space.x1,space.z2-space.z1
    if kind.filled then return self:solid(x,self.y,z,w,self.clear+0.26,d) end
    if kind.closed then return end
    local arriving = space.kind=="stair" and #self.building.arrivals[self.plan.level]>0
    if not kind.outdoor and not arriving then
        self:part(x,self.y-0.02,z,w,0.04,d,(Finish.of(self.building,space)))
    end
    if self.plan.level>0 and not arriving and space.kind~="landing" then self:solid(x,self.y-0.25,z,w,0.25,d) end
    if kind.outdoor or space.kind=="stair" and self.rising then return end
    self:part(x,self.y+self.clear+0.03,z,w,0.06,d,Finish.ceiling)
    self:solid(x,self.y+self.clear,z,w,0.26,d)
end

local function stairs(self)
    local b,plan = self.building,self.plan
    local function part(...) self:part(...) end
    local function solid(...) self:solid(...) end
    for _,list in ipairs({plan.flights,b.arrivals[plan.level]}) do
        for _,f in ipairs(list) do
            if not b.exterior[f] then Flight.draw(part,b,f) end
        end
    end
    for _,f in ipairs(plan.flights) do Flight.solids(solid,b,f) end
    Flight.ends(function(x,y,z,w,h,d,color)
        self:part(x,y,z,w,h,d,color)
        self:solid(x,y-h/2,z,w,h,d)
    end,b,plan)
end

local function lamps(self)
    for _,s in ipairs(self.plan.spaces) do
        local kind = Kinds[s.kind]
        if not kind.closed and not kind.outdoor and s.kind~="lift" then
            local long = math.max(s.x2-s.x1,s.z2-s.z1)
            local count = math.max(1,math.floor(long/7+0.5))
            for i=1,count do
                local t = (i-0.5)/count
                local across = s.x2-s.x1>s.z2-s.z1
                local x = across and s.x1+t*(s.x2-s.x1) or (s.x1+s.x2)/2
                local z = across and (s.z1+s.z2)/2 or s.z1+t*(s.z2-s.z1)
                self.lamps[#self.lamps+1] = {x=x,y=self.y+self.clear-0.3,z=z,space=s,range=math.min(7,long+2.4)}
            end
        end
    end
end

local function construct(b,number,parts)
    local plan = b.plans[number]
    local self = setmetatable({building=b,plan=plan,number=number,y=b.heights[number],clear=b:ceiling(number),
        parts=parts,solids={},doors={},lamps={},seats={},items={}},Level)
    for _,f in ipairs(plan.flights) do self.rising = b.heights[f.upper] end
    for _,space in ipairs(plan.spaces) do decks(self,space) end
    for _,e in ipairs(plan.walls) do
        if e.kind=="wall" then wall(self,e) else rail(self,e) end
    end
    stairs(self)
    return self
end

-- The visible boxes of one storey. Only a client that comes close asks for them.
function Level.shape(b,number)
    local self = construct(b,number,{})
    for _,d in ipairs(self.plan.doors) do
        local x,z = Doors.plate(d)
        if x then self:part(x,self.y+1.56,z,0.2,0.13,0.018,enamel) end
    end
    inset(self.parts,self.plan.walls)
    return self.parts
end

-- Colliders, doors, lamps and furniture of one storey, all from its rectangles.
function Level.new(b,number,objects)
    local self = construct(b,number)
    lamps(self)
    for i,d in ipairs(self.plan.doors) do
        self.doors[i] = Doors.new(self,d,i)
        self.doors[i].home = self
    end
    Furnish.level(self,objects)
    return self
end

return Level
