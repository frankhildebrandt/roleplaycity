local Ahead = require("games.linden.klint.homes.ahead")
local Ascent = require("games.linden.klint.homes.studio.ascent")
local Cabin = require("games.linden.klint.homes.cabin")
local Covers = require("games.linden.klint.homes.covers")
local Doors = require("games.linden.scenery.doors")
local Dressing = require("games.linden.klint.homes.dressing")
local Frame = require("games.linden.scenery.coast.frame")
local Glow = require("games.linden.klint.homes.dressing.glow")
local glaze = require("games.linden.scenery.glazing")
local Kinds = require("games.linden.klint.homes.kinds")
local report = require("games.linden.klint.lamp")
local Level = require("games.linden.klint.homes.level")
local Models = require("games.linden.klint.homes.models")
local Plan = require("games.linden.klint.homes.plan")
local Plates = require("games.linden.klint.homes.plates")
local Stock = require("games.linden.klint.homes.stock")
local Storeys = require("games.linden.klint.homes.storeys")
local Interior = {near=13,open=85,far=170}
Interior.__index = Interior

function Interior.new()
    return setmetatable({rooms={},queue={},models=Models.new(),covers=Covers.new(),leaves={},ahead=Ahead.new()},Interior)
end

local function key(b,n) return b.number*8+n end

local function distance(b,x,z)
    local u,v = b:locate(x,z)
    local r = b.reach
    return math.max(r.x1-u,u-r.x2,r.z1-v,v-r.z2,0)
end

-- Around a stair both neighbouring storeys must stand before anyone arrives there.
local function around(b,n,u,v,want)
    want(b,n,true)
    if b.ascent and Ascent.around(b,u,v) then
        for other=math.max(0,n-1),math.min(b.top,n+1) do want(b,other) end
    end
    for _,list in ipairs({b.plans[n].flights,b.arrivals[n]}) do
        for _,f in ipairs(list) do
            if math.abs(u-f.x)<f.half+3 and math.abs(v-f.z)<f.length+3 then want(b,f.lower==n and f.upper or f.lower) end
        end
    end
end

-- The storeys to load, the closest house first and from the ground up.
local function select(self,player)
    local wanted,order = {},{}
    local function want(b,n,now)
        local id = key(b,n)
        local entry = wanted[id]
        if not entry then
            entry = {b=b,n=n,id=id,gap=distance(b,player.x,player.z)}
            order[#order+1] = entry
        end
        entry.now = entry.now or now
        wanted[id] = entry
    end
    self.close = {}
    for _,b in ipairs(Stock.all()) do
        local close = math.abs(b.x-player.x)<Interior.far and math.abs(b.z-player.z)<Interior.far
        if close or b.outline then self.close[#self.close+1] = b end
        if close then
            local gap = distance(b,player.x,player.z)
            if b.open and gap<Interior.open then
                for level=0,b.top do want(b,level) end
            elseif gap<(b.near or Interior.near) then want(b,0) end
            local n = player.state and player.state.floor or 0
            if gap==0 and n<=b.top then
                local u,v = b:locate(player.x,player.z)
                if n>0 or Plan.at(b.plans[0],u,v) then around(b,n,u,v,want) end
            end
        end
    end
    table.sort(order,function(p,q)
        if p.gap~=q.gap then return p.gap<q.gap end
        return p.id<q.id
    end)
    return wanted,order
end

-- Build in small steps. Somebody who already stands in the rooms cannot wait for the next frame.
local function build(self,room)
    return coroutine.wrap(function()
        local level = Storeys.get(self.world.objects,room.b,room.n)
        coroutine.yield()
        local mesh = Geometry.new()
        local parts,coats,faces = Level.shape(room.b,room.n)
        for i,p in ipairs(parts) do
            mesh:box(p[1],p[2],p[3],p[4],p[5],p[6],p[7])
            if i%400==0 then coroutine.yield() end
        end
        for _,c in ipairs(coats) do glaze(Frame.new(mesh,{x=0,z=0},c),0,0,0,c.w,c.h,0.02) end
        Dressing.draw(mesh,level,faces,self.world.objects,coroutine.yield)
        mesh:upload()
        room.batches = {}
        self.models:fill(room.batches,level.items,coroutine.yield)
        room.glow = Glow.of(level)
        room.mesh,room.level = mesh,level
        return true
    end)
end

local function release(self,room)
    if room.mesh then room.mesh:release() end
    self.models:release(room.batches)
end

-- Glass houses show all their rooms from the street, others only the ground floor.
local function margin(room)
    return room.b.open and Interior.open+9 or room.n==0 and (room.b.near or Interior.near)+9 or 3
end

function Interior:update(world,player)
    if not world.objects or player.z<10000 then return end
    if self.world~=world then
        for id,room in pairs(self.rooms) do release(self,room) self.rooms[id]=nil end
        self.world,self.ahead = world,Ahead.new()
    end
    self.ahead:update(world.objects,player)
    local wanted,order = select(self,player)
    local idle = true
    for id,room in pairs(self.rooms) do
        if not wanted[id] and distance(room.b,player.x,player.z)>margin(room) then
            release(self,room)
            self.rooms[id] = nil
        end
    end
    for _,entry in ipairs(order) do
        local id = entry.id
        local room = self.rooms[id]
        if not room then
            room = {b=entry.b,n=entry.n}
            room.build = build(self,room)
            self.rooms[id] = room
        end
        while room.build and (entry.now or idle) do
            idle = false
            if room.build() then room.build = nil end
        end
    end
end

function Interior:shows(door)
    local room = door.home and self.rooms[key(door.building,door.floor)]
    return room and room.level~=nil
end

-- People on balconies, walkways and roofs are always in sight, people indoors only with their rooms.
function Interior:visible(actor)
    local n = actor.state and actor.state.floor or 0
    if n==0 or actor.flight then return true end
    local b,u,v = Stock.at(actor.x,actor.z)
    if not b or n>b.top then return true end
    local room = self.rooms[key(b,n)]
    if room and room.level then return true end
    local space = Plan.at(b.plans[n],u,v)
    return space==nil or Kinds[space.kind].outdoor==true
end

function Interior:draw(renderer,tiles)
    for _,room in pairs(self.rooms) do
        if room.level then
            local b = room.b
            renderer:draw(room.mesh,b.x,b.y,b.z,b.yaw,0,0)
            self.models:draw(renderer,room.batches)
            if room.n>0 then
                for _,door in ipairs(room.level.doors) do Doors.draw(renderer,self.leaves,door,self.world,self) end
            end
        end
    end
    for _,b in ipairs(self.close or {}) do
        -- Villa windows have real openings in the two nearest meshes and solid panes beyond them.
        if not b.outline or tiles:showsDetail(b.x,b.z,1) then
            self.covers:draw(renderer,b,function(n)
                local room = self.rooms[key(b,n)]
                return room and room.level
            end)
        end
    end
end

-- Only lamps around the player burn. Closed doors and ceilings hide the others anyway.
function Interior:lights(renderer)
    for _,room in pairs(self.rooms) do
        if room.level then
            local b = room.b
            for _,l in ipairs(room.level.lamps) do
                local x,z = b:point(l.x,l.z)
                report(renderer,x,b.y+l.y,z,l.range,0xffdfb4,l.space.unit and 0.6 or 0.68,false,1.35)
            end
            for _,l in ipairs(room.glow) do report(renderer,l.x,l.y,l.z,l.range,0xffc890,l.gain,false,1.35) end
        end
    end
end

-- Small number plates at eye level beside the flat doors.
function Interior:labels(fonts)
    for _,room in pairs(self.rooms) do
        if room.level then
            local b = room.b
            Cabin.label(fonts.bold,room.level)
            Ascent.label(fonts.bold,room.level)
            local plan = b.plans[room.n]
            for _,d in ipairs(plan.doors) do
                local u,v,out = Plates.place(plan,d)
                if u then
                    local x,z = b:point(u,v+out*0.012)
                    fonts.bold:sign(d.unit.label,x,b.y+b.heights[room.n]+Plates.above,z,0.075,b.yaw+(out<0 and math.pi or 0),0xe6cf95,0.006)
                end
            end
        end
    end
end

return Interior
