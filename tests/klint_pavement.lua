local Buckets = require("engine.world.buckets")
local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Plan = require("games.linden.klint.plan")
local Roads = require("games.linden.klint.lanes.roads")
local Lanes = require("games.linden.klint.lanes")
local Street = require("games.linden.klint.streets")
local Walk = require("games.linden.klint.sidewalk")
local Bridges = require("games.linden.klint.bridges")
local Feeds = require("games.linden.klint.expressway.feeds")
local Parking = require("games.linden.klint.parking")
local Sites = require("games.linden.klint.parking.sites")
local min,max = math.min,math.max
local size = 8
local mesh,faces,samples
local g = {}
function g:tube() end
function g:oval() end
function g:joint() end

local function side(a,b,x,z)
    return (b.z-a.z)*(x-a.x)-(b.x-a.x)*(z-a.z)
end

-- A common edge is fine. A positive area shared by two asphalt faces is not.
local function separate(p,q)
    local a = p[3]
    for _,b in ipairs(p) do
        if side(a,b,q[1].x,q[1].z)<=1e-7 and side(a,b,q[2].x,q[2].z)<=1e-7
            and side(a,b,q[3].x,q[3].z)<=1e-7 then return true end
        a=b
    end
end

function g:triangle(x,y,z,u,v,w,l,h,r,color)
    if color==M.road+0x4f4e4c then
        if max(y,v,h)>0.055001 then return end
    elseif color~=Walk.asphalt and color~=Bridges.asphalt and color~=M.road+0x5f5d5b then return end
    x,u,l = x+self.x,u+self.x,l+self.x
    z,w,r = z+self.z,w+self.z,r+self.z
    local face = {{x=x,z=z},{x=u,z=w},{x=l,z=r}}
    assert(side(face[1],face[2],l,r)>0,("Inverted asphalt at %.3f, %.3f"):format(x,z))
    local left,top = min(x,u,l),min(z,w,r)
    local right,bottom = max(x,u,l),max(z,w,r)
    for i=math.floor(left/size),math.floor(right/size) do
        for j=math.floor(top/size),math.floor(bottom/size) do
            for _,other in ipairs(mesh:at(i*size,j*size) or {}) do
                if not separate(face,other) and not separate(other,face) then
                    error(("Overlapping asphalt at %.3f, %.3f and %.3f, %.3f"):format(x,z,other[1].x,other[1].z))
                end
            end
        end
    end
    mesh:add(face,left,top,right,bottom)
    faces=faces+1
end

function g:box(x,y,z,w,h,d,color,yaw)
    if math.abs(math.sin(yaw))>0.5 then w,d=d,w end
    local a,b,c,e = x-w/2,z-d/2,x+w/2,z+d/2
    self:triangle(a,y,b,a,y,e,c,y,e,color)
    self:triangle(a,y,b,c,y,e,c,y,b,color)
end

-- Nearby geometry uses cell-local coordinates. The horizon uses world coordinates.
local function draw(detail)
    mesh,faces,samples = Buckets.new(size),0,0
    local bounds = Plan.bounds
    for i=math.floor(bounds.left/48),math.ceil(bounds.right/48) do
        for j=math.floor(bounds.top/48),math.ceil(bounds.bottom/48) do
            local cell = {x=i*48,z=j*48,solids={}}
            cell.name,cell.style = Plan.district(cell.x,cell.z)
            Lanes.populate(cell)
            Bridges.populate(cell)
            Street.populate(cell)
            g.x,g.z = 0,0
            if detail<3 then g.x,g.z=cell.x,cell.z end
            Lanes.draw(g,cell,detail)
            Bridges.draw(g,cell,detail)
            Street.draw(g,cell,detail)
            Feeds.draw(g,cell,detail)
        end
    end
end

local function covered(x,z)
    for _,p in ipairs(mesh:at(x,z) or {}) do
        if side(p[1],p[2],x,z)>=-1e-7 and side(p[2],p[3],x,z)>=-1e-7
            and side(p[3],p[1],x,z)>=-1e-7 then return true end
    end
end

local function paved(x,z)
    samples=samples+1
    if not covered(x,z) then error(("Missing asphalt at %.3f, %.3f"):format(x,z)) end
end

-- Include the rotated parking slabs in the overlap check and sweep both kerb cuts to their edges.
local function driveways()
    local apron = {tri=function(_,...) g:triangle(...) end}
    function apron:box(x,y,z,w,h,d,color,yaw)
        if color==M.asphalt+0x545450 then Paint.sheet(self,x,y+h/2,z,w,d,Walk.asphalt,math.deg(yaw)) end
    end
    g.x,g.z = 0,0
    for _,p in ipairs(Sites) do
        if p.lane then
            Parking.draw(apron,{x=math.floor(p.x/48+0.5)*48,z=math.floor(p.z/48+0.5)*48},3)
            for i=-10,10 do
                paved(Sites.point(p,i*0.349,p.road-3.49))
                for j=0,100 do
                    local x,z = Sites.point(p,i*0.349,p.d/2+(p.road-p.d/2)*j/100)
                    paved(x,z)
                    local y = Parking.ground(x,z) or Lanes.lift(x,z)
                    assert(y>=0.0449 and y<=0.05,("Parking kerb at %.2f, %.2f"):format(x,z))
                end
            end
            for side=-1,1,2 do assert(Lanes.lift(Sites.point(p,side*4.5,p.road-4.1))>0.15) end
        end
    end
end

-- Follow the rendered road from the ferry, also across unnamed mid-block junctions.
local function network()
    local queue,visited = {},{}
    local function visit(x,z)
        local key = x+4096*z
        if visited[key]~=nil then return end
        visited[key] = covered(x,z) or false
        if visited[key] then queue[#queue+1]={x,z} end
    end
    visit(408,11530)
    local nextPoint = 1
    while nextPoint<=#queue do
        local x,z = unpack(queue[nextPoint])
        visit(x+2,z)
        visit(x-2,z)
        visit(x,z+2)
        visit(x,z-2)
        nextPoint=nextPoint+1
    end

    return function(x,z)
        local u,v = 2*math.floor(x/2+0.5),2*math.floor(z/2+0.5)
        assert(visited[u+4096*v],("Disconnected road at %.2f, %.2f"):format(x,z))
    end
end

local function check(detail)
    draw(detail)
    driveways()
    local connected = network()
    -- Sweep both lanes and their edges, including crossings between control points.
    for _,r in ipairs(Roads.build()) do
        if r.path then
            connected(r.x,r.z)
            connected(r.u,r.v)
            local n = math.ceil(r.length*2)
            for i=0,n do
                local d = r.length*i/n
                for _,offset in ipairs({-3.35,-1.7,0,1.7,3.35}) do
                    local x,z = r.x+r.dx*d-r.dz*offset,r.z+r.dz*d+r.dx*offset
                    if r.flare then
                        x = x+offset*(r.dz-r.flare/r.width)*(1-i/n)
                        z = z-offset*r.dx*(1-i/n)
                    end
                    paved(x,z)
                    local y = max(Walk.lift(x,z),Lanes.lift(x,z))
                    assert(y>=0.0299 and y<=0.055,("Kerb at %.2f, %.2f"):format(x,z))
                end
            end
        end
    end

    -- All four lanes at the foot of the elevated spur merge into Belt Approach.
    for _,dx in ipairs({-7.4,-2,2,7.4}) do paved(24+dx,12577) end
    for _,bridge in ipairs(Plan.bridges) do
        for x=bridge.x-96,bridge.x+96 do
            for _,d in ipairs({-7.3,0,7.3}) do paved(x,bridge.z+d) end
        end
    end

    for _,block in ipairs(Plan.blocks) do
        for x=block.left+24,block.right,48 do
            for z=block.top+24,block.bottom,48 do
                local sx,sz = Plan.quadrant(x,z)
                local a,b = x+24*sx,z+24*sz
                local walk = Walk.at(x,z)
                if walk.row or walk.column then connected(a,b) end
                if walk.row and walk.column then paved(a-7.7*sx,b-7.7*sz) end
                for _,offset in ipairs({-7.3,0,7.3}) do
                    for d=0,48 do
                        if walk.row then paved(a-d*sx,b+offset) end
                        if walk.column then paved(a+offset,b-d*sz) end
                    end
                end
            end
        end
    end

    for _,path in ipairs(Feeds.paths) do
        local a,b = path[1],path[2]
        if a.y~=0 then a,b=path[#path],path[#path-1] end
        for i=0,6 do
            local x,z = a.x+(a.x-b.x)*i*3/8,a.z+(a.z-b.z)*i*3/8
            for _,offset in ipairs({-4.8,0,4.8}) do
                paved(x+(b.z-a.z)*offset/2,z-(b.x-a.x)*offset/2)
            end
            assert(math.abs(Walk.lift(x,z)-(0.049-0.019*i/6))<1e-6,("Ramp at %g, %g"):format(x,z))
        end
    end
    print(("Klint · LOD %d · %d asphalt faces, %d road samples"):format(detail,faces,samples))
end

check(3)
check(0)
