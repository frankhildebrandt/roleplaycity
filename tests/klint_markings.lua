local Buckets = require("engine.world.buckets")
local Plan = require("games.linden.klint.plan")
local Street = require("games.linden.klint.streets")
local Bridges = require("games.linden.klint.bridges")
local Lanes = require("games.linden.klint.lanes")
local Roads = require("games.linden.klint.lanes.roads")
local Terminal = require("games.linden.klint.airport.terminal")
local Walk = require("games.linden.klint.sidewalk")
local Profile = require("games.linden.klint.lanes.profile")
local chalk = require("games.linden.scenery.materials").chalk
local paint = Buckets.new(12)
local function ignore() end
local mesh = {tube=ignore,oval=ignore,box=ignore,plant=ignore,grass=ignore,still=ignore,joint=ignore,vertexCount=ignore,wallUV=ignore}
local faces,arms,crossings,stops = 0,0,0,0

local function side(a,b,p)
    return (b.z-a.z)*(p.x-a.x)-(b.x-a.x)*(p.z-a.z)
end

-- A separating edge allows a shared seam but never a shared patch of paint.
local function separate(a,b)
    local p=a[3]
    for _,q in ipairs(a) do
        if side(p,q,b[1])<=1e-8 and side(p,q,b[2])<=1e-8 and side(p,q,b[3])<=1e-8 then return true end
        p=q
    end
end

function mesh:triangle(x,y,z,u,v,w,a,b,c,color)
    if y>0.1 or color<chalk or color>=chalk+0x1000000 then return end
    x,z,u,w,a,c=x+self.x,z+self.z,u+self.x,w+self.z,a+self.x,c+self.z
    local tri={{x=x,z=z},{x=u,z=w},{x=a,z=c},grid=self.grid}
    assert(side(tri[1],tri[2],tri[3])>0,"Reversed paint at "..x..","..z)
    local left,right = math.min(x,u,a),math.max(x,u,a)
    local top,bottom = math.min(z,w,c),math.max(z,w,c)
    for i=math.floor(left/paint.size),math.floor(right/paint.size) do
        for j=math.floor(top/paint.size),math.floor(bottom/paint.size) do
            for _,other in ipairs(paint:at(i*paint.size,j*paint.size) or {}) do
                if not separate(tri,other) and not separate(other,tri) then
                    error(("Paint overlap at %.3f, %.3f"):format(x,z))
                end
            end
        end
    end
    if not self.grid and (not self.terminal or y>0.06) then
        for _,p in ipairs(tri) do
            local h = math.max(Lanes.lift(p.x,p.z),Walk.lift(p.x,p.z))
            if h<0.0299 or h>=y then error(("Off the road at %.3f, %.3f"):format(p.x,p.z)) end
        end
    end
    paint:add(tri,left,top,right,bottom)
    faces=faces+1
end

local function marked(x,z,grid)
    local p={x=x,z=z}
    for _,t in ipairs(paint:at(x,z) or {}) do
        if (not grid or t.grid) and side(t[1],t[2],p)>=-1e-8 and side(t[2],t[3],p)>=-1e-8
            and side(t[3],t[1],p)>=-1e-8 then return true end
    end
    return false
end

-- Check each inbound lane once, including absent arms at the park and the waterfront.
local function approach(cell)
    local s,t = cell.sx,cell.sz
    local x,z = cell.x+24*s,cell.z+24*t
    local dx,dz = s~=t and -s or 0,s==t and -t or 0
    local present = dx~=0 and cell.eastWest or dz~=0 and cell.northSouth
    for _,bridge in ipairs(Plan.bridges) do
        if z==bridge.z and x+96*dx==bridge.x and dx~=0 then present=true end
    end
    local function at(u,v)
        return marked(x+dx*u-dz*v,z+dz*u+dx*v,true)
    end
    local name = ("%.0f,%.0f towards %d,%d"):format(x,z,dx,dz)
    local zebra = at(Profile.crossing,0.57)
    for i=-6,5 do assert(at(Profile.crossing,0.57+1.14*i)==zebra,"Partial crossing at "..name) end
    if present then arms=arms+1 else assert(not zebra and not at(16,0.156),"Ghost arm at "..name) end
    if zebra then crossings=crossings+1 end
    local controlled = cell.signal or cell.stopSign
    assert(not at(Profile.stop,2.94),"Outbound stop at "..name)
    assert(at(Profile.stop,-2.94)==(controlled~=nil),"Wrong stop at "..name)
    if controlled then
        assert(present and zebra,"Missing crossing at "..name)
        stops=stops+1
    end
end

local cells,bounds = {},Plan.bounds
for i=math.floor(bounds.left/48),math.ceil(bounds.right/48) do
    for j=math.floor(bounds.top/48),math.ceil(bounds.bottom/48) do
        local x,z=i*48,j*48
        local cell={x=x,z=z,solids={},seats={},style=select(2,Plan.district(x,z))}
        mesh.x,mesh.z,mesh.grid=x,z,true
        Street.populate(cell)
        Bridges.populate(cell)
        Street.draw(mesh,cell,1)
        Bridges.draw(mesh,cell,1)
        if cell.junction then cells[#cells+1]=cell end
        mesh.grid=false
        Lanes.populate(cell)
        Lanes.draw(mesh,cell,1)
        if x==96 and z==13056 then
            Terminal.populate(cell)
            mesh.terminal=true
            Terminal.draw(mesh,cell,1)
            mesh.terminal=false
        end
    end
end
for _,cell in ipairs(cells) do approach(cell) end
assert(arms>300 and crossings>300 and stops>100)

-- A line reaching a bend from both directions must also cover the angle bisector.
local joins = 0
for _,a in ipairs(Roads.build()) do
    local b = a.path and a.path[a.index+1]
    if b then
        local dot = a.dx*b.dx+a.dz*b.dz
        if dot<0.999 then
            for _,r in ipairs({-0.13,0.13}) do
                local x,z = a.u,a.v
                if marked(x-0.4*a.dx-r*a.dz,z-0.4*a.dz+r*a.dx) and marked(x+0.4*b.dx-r*b.dz,z+0.4*b.dz+r*b.dx) then
                    assert(marked(x-r*(a.dz+b.dz)/(1+dot),z+r*(a.dx+b.dx)/(1+dot)),"Open bend at "..x..","..z)
                    joins=joins+1
                end
            end
        end
    end
end
assert(joins>700)

-- Test both sides of the Five Points seam and the pedestrian route to the terminal.
local centre = require("games.linden.klint.lanes.points")
for _,angle in ipairs(Roads.arms) do
    local c,s = math.cos(angle),math.sin(angle)
    local function at(d,r)
        return marked(centre.x+c*d-s*r,centre.z+s*d+c*r)
    end
    assert(at(15.91,-1.79) and not at(15.91,1.79))
    for _,d in ipairs({17.99,18.01}) do
        for _,r in ipairs({-3.28,-0.13,0.13,3.28}) do assert(at(d,r),"Five Points seam at "..angle.." / "..r) end
    end
end
assert(marked(82.1,13041.71) and not marked(84,13042.09))
assert(marked(87.86,13040) and not marked(87.86,13043.4))
assert(not marked(87,13041.88) and not marked(81,13041.62))
assert(not marked(648,11688.156) and not marked(226.2,11589.93,true))
assert(not marked(673,11983.09) and marked(667,11983.09))
for side=-1,1,2 do assert(marked(24+side*0.49,12576.01)) end
print(("Klint · %d paint triangles, %d arms, %d crossings, %d stops, %d joins"):format(faces,arms,crossings,stops,joins))
