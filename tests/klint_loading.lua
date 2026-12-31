local Collision = require("engine.world.collision")
local Vehicle = require("games.linden.vehicles.collision")
local truck = {spec=require("games.linden.vehicles.transit.truck")}
local world = require("engine.world").new(require("games.linden").layout)
local fleet = {world=world,list={}}
local M = require("games.linden.scenery.materials")
local Freight = require("games.linden.klint.freight")
local Shipyard = require("games.linden.klint.shipyard")
local abs = math.abs
local function ignore() end
local mesh = {tube=ignore}
local skids,tracks,poses = 0,0,0
local samples = {}

-- Follow the centre between the outer tyres. A long truck can clip a support even with clear wheels.
local function sweep()
    local function centre(i)
        local p = samples[i]
        if p and p.right-p.left>2 then return (p.left+p.right)/2 end
    end
    for i in pairs(samples) do
        local x,a,b = centre(i),centre(i-8),centre(i+8)
        if x and a and b then
            local z,yaw = i/8,math.atan2(b-a,2)
            assert(not Vehicle.blocked(fleet,truck,x,world:height(x,z),z,yaw),
                ("Truck struck a solid at %.2f / %.2f"):format(x,z))
            poses = poses+1
        end
    end
    samples = {}
end

-- Check the whole tread, including the turns between the stacks and the octagonal tank bases.
local function edge(cell,x,z,u,w)
    local a = {x=x+cell.x,y=0.031,z=z+cell.z}
    local b = {x=u+cell.x,y=0.031,z=w+cell.z}
    for _,box in ipairs(cell.solids) do
        assert(Collision.trace(box,a,b,0.08)==1,("Tyre struck a solid at %.2f / %.2f"):format(a.x,a.z))
    end
    if z==w and abs(z)==24 then
        local ends = mesh.ends
        ends[#ends+1] = ("%.6f %.6f"):format(math.min(x,u),math.max(x,u))
    end
    if z==w then return end
    if a.z>b.z then a,b=b,a end
    for i=math.ceil(a.z*8),math.floor(b.z*8) do
        local p = a.x+(b.x-a.x)*(i/8-a.z)/(b.z-a.z)
        local span = samples[i] or {left=p,right=p}
        span.left,span.right = math.min(span.left,p),math.max(span.right,p)
        samples[i] = span
    end
end

function mesh:triangle(x,y,z,u,v,w,a,b,c,color)
    if color~=M.asphalt+0x474440 and color~=M.asphalt+0x57524b then return end
    assert(self.detail==0 and y==0.031 and y==v and y==b)
    assert((w-z)*(a-x)>(u-x)*(c-z))
    edge(self.cell,x,z,u,w)
    edge(self.cell,u,w,a,c)
    edge(self.cell,a,c,x,z)
    tracks = tracks+1
end

-- Every pallet must rest on the deck and fit entirely inside a single occupied container footprint.
function mesh:box(x,y,z,w,h,d,color,yaw)
    if color~=M.planks+0x684d34 then return end
    assert(self.detail==0 and abs(y-h/2-0.18)<1e-6)
    if abs(math.sin(yaw))>0.5 then w,d=d,w end
    for _,box in ipairs(self.cell.solids) do
        if box.h==2.6 and abs(x+self.cell.x-box.x)+w/2<=box.w/2 and abs(z+self.cell.z-box.z)+d/2<=box.d/2 then
            skids = skids+1
            return
        end
    end
    error("Unprotected freight in the aisle")
end

for detail=0,3 do
    for x=-336,-288,48 do
        local join
        for z=11904,12048,48 do
            local cell = world.grid:at(x,z)
            mesh.cell,mesh.detail,mesh.ends = cell,detail,{}
            Freight.draw(mesh,cell,detail)
            if detail==0 then
                assert(#mesh.ends==4)
                table.sort(mesh.ends)
                local ends = table.concat(mesh.ends," ")
                if join then
                    assert(join==ends,"Broken tyre tracks at the slab joint")
                    sweep()
                    join=nil
                else
                    join=ends
                end
            end
        end
    end
end
assert(skids==10 and tracks>350 and poses>2300)

-- Project a rust vertex into the actual primer mesh, including the tapered bow.
local function onPlate(plates,x,y,z)
    for _,plate in ipairs(plates) do
        local a,b,c,u,v,w,l,m,n = unpack(plate)
        local area = (v-b)*(n-c)-(w-c)*(m-b)
        local s = ((y-b)*(n-c)-(z-c)*(m-b))/area
        local t = ((v-b)*(z-c)-(w-c)*(y-b))/area
        if x*a>0 and s>=-1e-6 and t>=-1e-6 and s+t<=1.000001 then
            local gap = abs(x)-abs(a+s*(u-a)+t*(l-a))
            if gap>0.007 and gap<0.021 then return true end
        end
    end
end

local ship = {box=ignore}
local streaks,apron,wheels = 0,0,0

-- A rolling tread spans the polished rail head, with a vertex at its lowest point.
function ship:tube(x,y,z,u,v,w,r,tip,n,color)
    if color~=M.iron+0x585852 then return end
    local rail = self.rail
    assert(self.detail==0 and z==w and y==v and r==tip and n%4==0)
    assert(x<rail.left and u>rail.right and z-r>rail.first and z+r<rail.last)
    assert(abs(y-r-rail.y)<1e-6)
    wheels = wheels+1
end

function ship:triangle(x,y,z,u,v,w,a,b,c,color)
    if color==M.iron+0xa09888 then
        assert(self.detail==0 and y==v and y==b and (w-z)*(a-x)>(u-x)*(c-z))
        self.rail = {left=math.min(x,u,a),right=math.max(x,u,a),first=math.min(z,w,c),last=math.max(z,w,c),y=y}
    elseif color==M.iron+0x8a3928 then
        self.plates[#self.plates+1] = {x,y,z,u,v,w,a,b,c}
    elseif color==M.iron+0x623627 or color==M.iron+0xaa542f or color==M.iron+0xb09976 then
        assert(self.detail==0 and x*((v-y)*(c-z)-(w-z)*(b-y))>0)
        assert(onPlate(self.plates,x,y,z) and onPlate(self.plates,u,v,w) and onPlate(self.plates,a,b,c))
        streaks = streaks+1
    elseif self.lot.kind=="works" and y==0.028 then
        local function supported(p,q)
            local distance = math.max(abs(p)-self.lot.w/2,abs(q)-self.lot.d/2)
            assert(distance<=0 and distance>-2.5)
        end
        assert(self.detail==0 and (w-z)*(a-x)>(u-x)*(c-z))
        supported(x,z)
        supported(u,w)
        supported(a,c)
        apron = apron+1
    end
end

for _,p in ipairs(Shipyard.lots) do
    if p.kind=="slip" or p.kind=="works" then
        for detail=0,3 do
            ship.lot,ship.detail,ship.plates = p,detail,{}
            Shipyard.draw(ship,{x=p.x,z=p.z,shipyard={p}},detail)
        end
    end
end
assert(streaks>=40 and apron>=64 and wheels==12)
print(("Klint · %d tyre faces, %d truck poses, %d loaded pallets, %d hull streaks, %d apron faces, %d crane wheels")
    :format(tracks,poses,skids,streaks,apron,wheels))
