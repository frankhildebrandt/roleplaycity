-- Walk a place on foot. Gives the reached spots of every storey and lists closed off floor.
local Game = require("games.linden")
local Levels = require("games.linden.levels")
local Motion = require("games.linden.doors.motion")
local Storeys = require("games.linden.klint.homes.storeys")
local step,stride = 0.1,4096
local Walk = {step=step,stride=stride}
Walk.__index = Walk

-- The area spans x1 to x2 and z1 to z2. A home adds its upper storeys, its doors stand open. Other places name their
-- highest storey as "top" and tell with "floor" what belongs to each one.
function Walk.new(world,place)
    local self = setmetatable({world=world,place=place,home=place.home,top=place.home and place.home.top or place.top or 0,
        nx=math.floor((place.x2-place.x1)/step),nz=math.floor((place.z2-place.z1)/step),
        views={},free={},seen={}},Walk)
    for n=0,self.top do
        self.views[n],self.free[n],self.seen[n] = Levels.view(world,n),{},{}
        for _,door in ipairs(self.home and Storeys.get(world.objects,self.home,n).doors or {}) do
            world.open[door.id] = true
            Motion.advance(world,door)
        end
    end
    return self
end

function Walk:point(key) return self.place.x1+key%stride*step,self.place.z1+math.floor(key/stride)*step end

function Walk:key(x,z)
    return math.floor((z-self.place.z1)/step+0.5)*stride+math.floor((x-self.place.x1)/step+0.5)
end

function Walk:clear(n,key)
    local known = self.free[n]
    if known[key]==nil then
        local x,z = self:point(key)
        known[key] = not self.views[n]:blocked(x,z,Game.radius)
    end
    return known[key]
end

function Walk:neighbours(n,key)
    local list = {}
    for _,d in ipairs({1,-1,stride,-stride}) do
        local to = key+d
        local i,j = to%stride,math.floor(to/stride)
        if i>0 and i<self.nx and j>0 and j<self.nz and self:clear(n,to) then list[#list+1] = to end
    end
    return list
end

-- Take every step that a visitor can take from this point, over stairs as well.
function Walk:from(x,z)
    local queue,head = {},1
    local function visit(n,key)
        if self.seen[n][key] then return end
        self.seen[n][key] = true
        queue[#queue+1] = {n,key}
    end
    local start = self:key(x,z)
    assert(self:clear(0,start),"Something stands at the start of the walk")
    visit(0,start)
    while queue[head] do
        local n,key = unpack(queue[head])
        head = head+1
        local px,pz = self:point(key)
        for _,to in ipairs(self:neighbours(n,key)) do
            local p = {x=px,z=pz,state={floor=n}}
            local x,z = self:point(to)
            self.views[n]:move(p,x-px,z-pz,Game.radius)
            Levels.advance(self.world,p,pz,px)
            local m = p.state.floor or 0
            local arrived = math.abs(p.x-x)+math.abs(p.z-z)<1e-6
            if arrived and self.views[m] and math.abs(self.views[m]:height(p.x,p.z)-self.views[n]:height(px,pz))<0.62 then visit(m,to) end
        end
    end
    return self
end

local open = {stair=true,ascent=true,void=true}
-- Upstairs only the rooms and decks count. The well of a stair and the air of a high room stay open.
function Walk:floor(n,key)
    if self.place.floor then return self.place.floor(n,self:point(key)) end
    if n==0 then return true end
    local x,z = self:point(key)
    if math.abs(self.views[n]:height(x,z)-self.home.y-self.home.heights[n])>0.1 then return end
    local u,v = self.home:locate(x,z)
    for _,s in ipairs(self.home.plans[n].spaces) do
        if not open[s.kind] and u>s.x1 and u<s.x2 and v>s.z1 and v<s.z2 then return true end
    end
end

-- Free floor that nobody can enter hides behind furniture. Small gaps do not count.
function Walk:closed(report)
    for n=0,self.top do
        local known,seen = {},self.seen[n]
        local function fresh(key) return not known[key] and not seen[key] and self:floor(n,key) end
        for j=1,self.nz-1 do
            for i=1,self.nx-1 do
                local first = j*stride+i
                if fresh(first) and self:clear(n,first) then
                    local patch,at = {first},1
                    known[first] = true
                    while patch[at] do
                        for _,to in ipairs(self:neighbours(n,patch[at])) do
                            if fresh(to) then known[to],patch[#patch+1] = true,to end
                        end
                        at = at+1
                    end
                    if #patch*step^2>0.3 then report(n,#patch*step^2,self:point(patch[math.floor(#patch/2)+1])) end
                end
            end
        end
    end
end

-- Reached spots around a point, the nearest first.
function Walk:spots(n,x,z,range)
    local key,r,list = self:key(x,z),math.ceil(range/step),{}
    for j=-r,r do
        for i=-r,r do
            local to = key+j*stride+i
            if self.seen[n][to] then
                local px,pz = self:point(to)
                list[#list+1] = {x=px,z=pz,far=(px-x)^2+(pz-z)^2}
            end
        end
    end
    table.sort(list,function(a,b) return a.far<b.far end)
    return list
end

return Walk
