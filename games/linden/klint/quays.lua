local Plan = require("games.linden.klint.plan")
local Grounds = require("games.linden.klint.grounds")
local Buckets = require("engine.world.buckets")
local Collision = require("engine.world.collision")
local Quays = {width=1.65, top=0.055, apron=5.1, sections={}}
local abs = math.abs
local margin = 3
local sunk = Grounds.sea-0.45
local faces = Buckets.new(48)
local walls = Buckets.new(48)

-- A slab behind the coping needs flat land. The bluffs of The Breakers keep their rock.
local function level(p,c,s)
    for i=-1,1 do
        for _,v in ipairs({1.2,3,Quays.apron}) do
            local u = i*p.w*0.45
            if abs(Grounds.height(p.x+u*c+v*s,p.z+v*c-u*s))>0.01 then return false end
        end
    end
    return true
end

-- The cap is a small step from land, but a full retaining wall from the water.
local function add(p,c,s)
    p.paved = level(p,c,s)
    local w,d = p.w+0.05,Quays.width
    local rx,rz = (w*abs(c)+d*abs(s))/2,(w*abs(s)+d*abs(c))/2
    local box = {x=p.x,y=p.y-4.75,z=p.z,w=w,d=d,h=4.75+Quays.top,cos=c,sin=s,
                 rx=rx,rz=rz,volume=true,step=0.18,paved=p.paved}
    local x,z = p.x+24,p.z+24
    walls:add(p,x,z,x,z)
    Quays.sections[#Quays.sections+1] = p
    faces:add(box,x-rx-Quays.apron,z-rz-Quays.apron,x+rx+Quays.apron,z+rz+Quays.apron)
end

-- The exposed side of each quay faces out to sea. Leave the southern headlands rocky.
for _, coast in ipairs(Plan.coasts) do
    local a = coast[#coast]
    for _, b in ipairs(coast) do
        local dx,dz = b.x-a.x,b.z-a.z
        local length = math.sqrt(dx*dx+dz*dz)
        local n = math.ceil(length/15)
        for i = 1,n do
            local t = (i-0.5)/n
            local x,z = a.x+t*dx,a.z+t*dz
            if z < 12500 or (x < 408 and z < 12920) or not Grounds.clear(x,z,5) then
                local wall = {x=x,y=0,z=z,w=length/n,yaw=math.atan2(-dz,dx)}
                -- Keep the cap below the deck where an angled approach crosses the quay.
                for j=-2,2 do
                    if Plan.deck(x+j*dx/(4*n),z+j*dz/(4*n)) then wall.y=-0.16 break end
                end
                add(wall,dx/length,-dz/length)
            end
        end
        a = b
    end
end

function Quays.populate(cell)
    cell.walls = walls:at(cell.x,cell.z)
    local list = faces:at(cell.x,cell.z)
    if not list then return end
    for _,box in ipairs(list) do
        if abs(cell.x-box.x)<=24+box.rx and abs(cell.z-box.z)<=24+box.rz then
            cell.solids[#cell.solids+1] = box
        end
    end
end

-- Keep the narrow coping clear of shoreline boulders and tree trunks.
function Quays.clear(x,z,radius)
    local list = faces:at(x+24,z+24)
    if not list then return true end
    for _,box in ipairs(list) do
        if Collision.overlaps(box,x,z,radius) then return false end
    end
    return true
end

local function beside(box,x,z,reach)
    local dx,dz = x-box.x,z-box.z
    return abs(dx*box.cos-dz*box.sin)<box.w/2+reach and abs(dx*box.sin+dz*box.cos)<box.d/2+reach
end

-- Lower the drawn land right behind the wall. Its slope then stays below the slab instead of breaking through the face.
function Quays.bed(x,z,y)
    local list = y==0 and faces:at(x+24,z+24)
    if not list or Plan.shore(x,z)>2.1 then return end
    local covered = false
    for _,box in ipairs(list) do
        if beside(box,x,z,margin) then
            if not box.paved then return end
            covered = true
        end
    end
    return covered and sunk or nil
end

-- Nothing grows or lies about on the slab.
function Quays.paved(x,z,radius)
    for _,box in ipairs(faces:at(x+24,z+24) or {}) do
        if box.paved and beside(box,x,z,Quays.apron-Quays.width/2+radius) then return true end
    end
    return false
end

-- The top of the concrete at this point, or nothing beside it.
function Quays.cap(x,z)
    local top
    for _,box in ipairs(faces:at(x+24,z+24) or {}) do
        if Collision.overlaps(box,x,z,0.01) then top = math.max(top or -math.huge,box.y+box.h) end
    end
    return top
end

-- A two-metre terrain triangle can turn the vertical face into a ramp up to three metres wide.
function Quays.height(x,z,y)
    local list = faces:at(x+24,z+24)
    if not list then return y end
    local near,top
    for _,box in ipairs(list) do
        local dx,dz = x-box.x,z-box.z
        local u,v = abs(dx*box.cos-dz*box.sin)-box.w/2,abs(dx*box.sin+dz*box.cos)-box.d/2
        if u<=0 and v<=0 then top = math.max(top or y,box.y+box.h) end
        if u<margin and v<margin then near=true end
    end
    if top then return top end
    if near and y<0 then return Grounds.height(x,z) end
    return y
end

return Quays
