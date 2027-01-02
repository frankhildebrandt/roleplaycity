local Frame = require("games.linden.scenery.city.frame")
local Hanging = require("games.linden.klint.homes.hanging")
local Room = require("games.linden.klint.homes.room")
local Places = {}
Places.__index = Places
local casing,drapery,leaf,step,approach = 0.1,0.32,2.14,0.12,1

local function touches(p,q)
    return p.low<q.high and p.high>q.low and math.abs(p.x-q.x)*2<p.w+q.w and math.abs(p.z-q.z)*2<p.d+q.d
end

-- What already stands or hangs in one room: furniture, pictures and the leaves of open doors. The floor in front of every
-- door is a gate that only rugs may cross.
function Places.new(mesh,level,space,extents)
    local self = setmetatable({mesh=mesh,level=level,space=space,room=Room.new(level,space),taken={},gates={}},Places)
    local whole = {x=(space.x1+space.x2)/2,z=(space.z1+space.z2)/2,w=space.x2-space.x1,d=space.z2-space.z1,low=-1,high=99}
    for _,e in ipairs(extents) do if touches(e,whole) then self.taken[#self.taken+1] = e end end
    for _,d in ipairs(level.plan.doors) do
        local wide = (d.wide or d.width)+0.12
        self.gates[#self.gates+1] = {x=d.x,z=d.z,w=d.upright and 2*approach or wide,d=d.upright and wide or 2*approach,low=0,high=leaf}
    end
    self.room.rects = {}
    self.room:leaves(level)
    for _,r in ipairs(self.room.rects) do self.taken[#self.taken+1] = {x=r.x,z=r.z,w=r.w,d=r.d,low=0,high=leaf} end
    return self
end

function Places:frame(x,z,yaw,lift)
    return Frame.new(self.mesh,{x=0,z=0},{x=x,y=self.level.y+(lift or 0),z=z,yaw=yaw})
end

-- The frame of a piece of furniture.
function Places:model(item)
    local b = self.level.building
    local x,z = b:locate(item.x,item.z)
    return self:frame(x,z,item.yaw-b.yaw,item.y-b.y-self.level.y)
end

local function clear(list,box)
    for _,e in ipairs(list) do if touches(e,box) then return false end end
    return true
end

function Places:free(box) return clear(self.taken,box) end

-- Free and out of the way of every door.
function Places:open(box) return clear(self.taken,box) and clear(self.gates,box) end

-- Heights count from the floor. Curtains need some wall beside their window.
local function glazed(self,side,from,to,low,high)
    for _,o in ipairs(self.level.plan.openings) do
        if (o.upright or false)==(side.upright or false) and math.abs(o.line-side.at)<0.01 then
            local sill,top = o.low-self.level.y,o.high-self.level.y
            if from<o.at+o.width/2+drapery and to>o.at-o.width/2-drapery and low<top+0.25 and high>sill-0.1 then return true end
        end
    end
    return false
end

-- The place on this wall as a frame with +Z into the room, if it is bare, solid and out of the way of doors.
function Places:wall(side,along,half,low,high,deep)
    local room,upright = self.room,side.upright
    local from,to = along-half,along+half
    if from<(upright and room.z1 or room.x1)-0.1 or to>(upright and room.z2 or room.x2)+0.1 then return end
    if not room:clear(side,from-casing,to+casing,false,true) or glazed(self,side,from,to,low,high) then return end
    local depth = Hanging.depth(self.level,self.space,side,from,to)
    if not depth then return end
    local face = side.at+(side.nx+side.nz)*depth
    local middle = face+(side.nx+side.nz)*deep/2
    local box = {x=upright and middle or along,z=upright and along or middle,w=upright and deep or 2*half,d=upright and 2*half or deep,
        low=low,high=high}
    if not self:open(box) then return end
    self.taken[#self.taken+1] = box
    return self:frame(upright and face or along,upright and along or face,side.yaw)
end

-- Somewhere on the four walls, a bit beside the middle so that things do not line up, or as close to a corner as possible.
function Places:hang(dice,half,low,high,deep,corner)
    local first = dice:roll(4)
    for turn=0,3 do
        local side = self.room.sides[(first+turn)%4+1]
        local middle = (side.low+side.high)/2+dice:between(-0.15,0.15)*(side.high-side.low)
        if corner then middle = dice:chance(50) and side.low+half+casing or side.high-half-casing end
        for i=0,math.ceil((side.high-side.low)/step) do
            local k = self:wall(side,middle+(i%2==0 and 1 or -1)*math.ceil(i/2)*step,half,low,high,deep)
            if k then return k end
        end
    end
end

-- One piece of a collection that knows its own sizes. What stands on the floor prefers a corner, marks need to know the
-- colour of their wall.
function Places:fit(dice,things,name,wall)
    local half,low,high,deep = unpack(things.sizes[name])
    local k = self:hang(dice,half,low,high,deep,low==0)
    if k then things[name](k,dice,wall) end
    return k~=nil
end

-- A free rectangle of floor as close to the middle of the room as possible. The frame turns the longer side along X.
function Places:floor(w,d)
    local room = self.room
    local cx,cz = (room.x1+room.x2)/2,(room.z1+room.z2)/2
    local best,found = math.huge
    for _,turned in ipairs(room.x2-room.x1>=room.z2-room.z1 and {false,true} or {true,false}) do
        local u,v = turned and d or w,turned and w or d
        for x=room.x1+u/2+0.05,room.x2-u/2-0.05,step do
            for z=room.z1+v/2+0.05,room.z2-v/2-0.05,step do
                local away = (x-cx)^2+(z-cz)^2
                if away<best and self:free({x=x,z=z,w=u,d=v,low=-0.1,high=0.05}) then best,found = away,{x=x,z=z,w=u,d=v,turned=turned} end
            end
        end
        if found then break end
    end
    if not found then return end
    self.taken[#self.taken+1] = {x=found.x,z=found.z,w=found.w,d=found.d,low=-0.1,high=0.05}
    return self:frame(found.x,found.z,found.turned and math.pi/2 or 0)
end

return Places
