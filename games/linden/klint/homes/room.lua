local Leaf = require("games.linden.doors.leaf")
local Walkable = require("games.linden.klint.homes.walkable")
local Walls = require("games.linden.klint.homes.walls")
local Room = {}
local strip = 0.35
Room.__index = Room

-- Floor to keep free behind a door. Where it slides into the wall only the way in counts, no leaf turns.
local function swept(space,d)
    if space.kind=="bath" and d.swing==0 then return 0.33,0.88 end
    return d.width/2+0.08,d.style=="terrace" and 0.8 or d.style=="house" and 1.2 or 1.02
end

-- Free floor of one space without its walls. Everything is measured in the frame of the house.
function Room.new(level,space)
    local self = setmetatable({space=space,rects={},gates={},goals={},grain=Walkable.grain(space.kind)},Room)
    self.sides = {
        {name="z1",at=space.z1,low=space.x1,high=space.x2,nx=0,nz=1,yaw=0},
        {name="z2",at=space.z2,low=space.x1,high=space.x2,nx=0,nz=-1,yaw=math.pi},
        {name="x1",at=space.x1,low=space.z1,high=space.z2,nx=1,nz=0,yaw=math.pi/2,upright=true},
        {name="x2",at=space.x2,low=space.z1,high=space.z2,nx=-1,nz=0,yaw=-math.pi/2,upright=true},
    }
    for _,side in ipairs(self.sides) do
        side.open = self:neighbours(level.plan,side)
        local deep = Walls.depth(level.plan,space,side.upright or false,side.at)
        side.margin = deep==0 and #side.open>0 and 0 or math.max(0.13,deep+0.02)
        self[side.name] = side.at+(side.nx+side.nz)*side.margin
    end
    self:doors(level.plan)
    self:windows(level.plan)
    return self
end

-- Where a neighbour shares the open key there is no wall to lean against, only a way through.
function Room:neighbours(plan,side)
    local list,space = {},self.space
    if not space.open then return list end
    for _,other in ipairs(plan.spaces) do
        if other~=space and other.open==space.open then
            local touch = side.name=="z1" and other.z2 or side.name=="z2" and other.z1 or side.name=="x1" and other.x2 or other.x1
            local low = math.max(side.low,side.upright and other.z1 or other.x1)
            local high = math.min(side.high,side.upright and other.z2 or other.x2)
            if touch==side.at and high-low>0.2 then list[#list+1] = {low=low,high=high,space=other} end
        end
    end
    return list
end

-- A door needs its own floor. Each gate lists points to walk through, one of them has to stay free.
function Room:gate(side,x,z,w,d)
    local on = side.at+(side.nx+side.nz)*(side.margin+0.36)
    self.gates[#self.gates+1] = {{x=side.upright and on or x,z=side.upright and z or on}}
    self.rects[#self.rects+1] = {x=x,z=z,w=w,d=d,gate=true}
end

-- An open side without a wall may be furnished as long as one way through remains.
function Room:passage(side,low,high,beyond)
    local points,count = {beyond=beyond},math.max(1,math.floor((high-low-0.7)/0.3))
    local on = side.at+(side.nx+side.nz)*strip
    for i=0,count do
        local along = (low+high)/2+(i%2==0 and 1 or -1)*math.ceil(i/2)*0.3
        points[#points+1] = {x=side.upright and on or along,z=side.upright and along or on,nx=side.nx,nz=side.nz}
    end
    self.gates[#self.gates+1] = points
end

function Room:doors(plan)
    for _,side in ipairs(self.sides) do
        side.taken = {}
        for _,o in ipairs(side.open) do
            self:passage(side,o.low,o.high,o.space)
            side.taken[#side.taken+1] = {low=o.low,high=o.high,open=true}
        end
        for _,d in ipairs(plan.doors) do
            local on,along = d.upright and d.x or d.z,d.upright and d.z or d.x
            if (d.upright or false)==(side.upright or false) and math.abs(on-side.at)<0.01 and along>side.low and along<side.high then
                local half,deep = swept(self.space,d)
                local x = side.upright and side.at+side.nx*deep/2 or along
                local z = side.upright and along or side.at+side.nz*deep/2
                self:gate(side,x,z,side.upright and deep or 2*half,side.upright and 2*half or deep)
                side.taken[#side.taken+1] = {low=along-half,high=along+half}
            end
        end
    end
end

-- Open doors stand in the way like furniture.
function Room:leaves(level)
    local space = self.space
    for _,door in ipairs(level.doors) do
        for _,leaf in ipairs(door.swing~=0 and door.leaves or {}) do
            local pose = Leaf.pose(leaf,1,{})
            local x,z = level.building:locate(pose.x,pose.z)
            if x>space.x1 and x<space.x2 and z>space.z1 and z<space.z2 then
                local along = math.abs(pose.cos*level.building.cos+pose.sin*level.building.sin)>0.5
                self.rects[#self.rects+1] = {x=x,z=z,w=along and pose.w or door.d,d=along and door.d or pose.w}
            end
        end
    end
end

function Room:windows(plan)
    for _,side in ipairs(self.sides) do
        side.windows = {}
        for _,o in ipairs(plan.openings) do
            if o.space==self.space and (o.upright or false)==(side.upright or false) and math.abs(o.line-side.at)<0.01 then
                side.windows[#side.windows+1] = {low=o.at-o.width/2,high=o.at+o.width/2}
            end
        end
    end
end

function Room:free(x,z,w,d,ignore)
    if x-w/2<self.x1-0.001 or x+w/2>self.x2+0.001 or z-d/2<self.z1-0.001 or z+d/2>self.z2+0.001 then return false end
    for _,r in ipairs(self.rects) do
        if not (ignore and r.soft) and math.abs(r.x-x)*2<r.w+w-0.002 and math.abs(r.z-z)*2<r.d+d-0.002 then return false end
    end
    return true
end

-- Beside a stair there is a wall even towards an open neighbour. Whoever has found solid wall there skips that check.
function Room:clear(side,low,high,tall,walled)
    for _,span in ipairs(side.taken) do
        if not (walled and span.open) and low<span.high and high>span.low then return false end
    end
    for _,span in ipairs(tall and side.windows or {}) do
        if low<span.high and high>span.low then return false end
    end
    return true
end

-- Where the next room is furnished already, only the places that somebody reaches from there lead through.
function Room:join(rooms)
    for _,gate in ipairs(self.gates) do
        local other = rooms[gate.beyond]
        if other and other:passable() then
            local shared = {}
            for _,p in ipairs(gate) do
                if other.floor:reaches({x=p.x-2*strip*p.nx,z=p.z-2*strip*p.nz}) then shared[#shared+1] = p end
            end
            for i=1,#shared>0 and #gate or 0 do gate[i] = shared[i] end
        end
    end
end

-- Whatever cuts off a door or another piece is not placed.
function Room:passable()
    self.floor = self.floor or Walkable.new(self.x1,self.x2,self.z1,self.z2,self.grain)
    return self.floor:connects(self.rects,self.gates,self.goals)
end

return Room
