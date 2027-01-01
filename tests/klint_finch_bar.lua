-- Measure the drinks and the stock of the Velvet Finch with plain LuaJIT.
if not ... then package.path = "./?.lua;./?/init.lua;"..package.path end
local Frame = require("games.linden.scenery.city.frame")
local M = require("games.linden.scenery.materials")
local cocktails = require("games.linden.klint.clubs.cocktails")
local Finch = require("games.linden.klint.clubs.finch")
local tau = 2*math.pi

-- Collect points and the size of each part as the native geometry would draw it.
local function recorder()
    local mesh = {parts={},count=0}
    local function part(kind,color,triangles,...)
        mesh.count = mesh.count+triangles
        mesh.parts[#mesh.parts+1] = {kind=kind,color=color,...}
    end
    function mesh:triangle(a,b,c,d,e,f,g,h,i,color) part("triangle",color,1,{a,b,c},{d,e,f},{g,h,i}) end
    function mesh:tube(a,b,c,d,e,f,r,tip,sides,color)
        local flat = math.abs(b-e)<math.abs(a-d)+math.abs(c-f)
        local points = {}
        for s=1,sides do
            local u,v = math.cos(s*tau/sides),math.sin(s*tau/sides)
            points[2*s-1] = flat and {a,b+r*v,c} or {a+r*u,b,c+r*v}
            points[2*s] = flat and {d,e+tip*v,f} or {d+tip*u,e,f+tip*v}
        end
        part("tube",color,sides*4,unpack(points))
    end
    function mesh:oval(x,y,z,a,b,c,sides,color)
        part("oval",color,sides*(sides/2*2-2),{x-a,y,z},{x+a,y,z},{x,y-b,z},{x,y+b,z},{x,y,z-c},{x,y,z+c})
    end
    function mesh:box(x,y,z,w,h,d,color)
        part("box",color,12,{x-w/2,y-h/2,z-d/2},{x+w/2,y+h/2,z+d/2})
    end
    function mesh:triangles() return self.count end
    function mesh:smooth(_,from) assert(from<self.count) end
    return mesh
end

local mesh = recorder()
cocktails(Frame.new(mesh,{x=0,z=0},{x=0,y=0,z=0,yaw=0},0))
assert(mesh.count<12000,"Drinks use "..mesh.count.." triangles")

-- Ivo's hands, cuffs and napkin were measured between x -0.16 and 0.48, up to z -0.11 on this counter.
local reach = {-0.2,0.52,-0.08}
local glasses = {{-1.41,0.205},{0,0.18},{1.36,0.165}}
local levels = {}
for _,part in ipairs(mesh.parts) do
    for _,p in ipairs(part) do
        local x,y,z = unpack(p)
        assert(y>-1e-9 and y<0.3,"A part leaves the counter top")
        assert(math.abs(x)<2.1 and math.abs(z)<0.36,"A part hangs over the counter")
        assert(x<reach[1] or x>reach[2] or z>reach[3],"A part stands in the bartender's way")
        for i,glass in ipairs(glasses) do
            local r = math.sqrt((x-glass[1])^2+(z-glass[2])^2)
            if r<0.2 then assert(r<0.0701,("Glass %d reaches out to %.4f"):format(i,r)) end
        end
    end
end

-- Walls stay thin and open, normals point away from the wall, and no drink touches the glass or the lip.
for i,glass in ipairs(glasses) do
    local walls,drink,out,into = 0,0,0,0
    for _,part in ipairs(mesh.parts) do
        local x = (part[1][1]+part[2][1]+part[3][1])/3-glass[1]
        local z = (part[1][3]+part[2][3]+part[3][3])/3-glass[2]
        local material = math.floor(part.color/0x1000000)*0x1000000
        if part.kind=="triangle" and x*x+z*z<0.0052 then
            local a,b,c = unpack(part)
            local ux,uy,uz,vx,vy,vz = b[1]-a[1],b[2]-a[2],b[3]-a[3],c[1]-a[1],c[2]-a[2],c[3]-a[3]
            local nx,ny,nz = uy*vz-uz*vy,uz*vx-ux*vz,ux*vy-uy*vx
            assert(nx*nx+ny*ny+nz*nz>0,"Empty triangle")
            local y = (a[2]+b[2]+c[2])/3
            if material==M.pane then
                walls = walls+1
                if y>0.13 then if nx*x+nz*z>0 then out=out+1 else into=into+1 end end
            elseif material==M.lacquer and y>0.108 and y<0.168 then
                for _,p in ipairs(part) do
                    if p[2]<0.16 then drink = math.max(drink,p[2]) end
                end
            end
        end
    end
    assert(walls>800 and out>0 and into>0,"Glass "..i.." is not hollow")
    assert(drink>0.13 and drink<0.157,"Glass "..i.." is filled to "..drink)
    for _,level in ipairs(levels) do assert(math.abs(level-drink)>0.003,"Two glasses hold the same") end
    levels[i] = drink
end

-- Read real product sizes. Nothing touches a neighbour, a post, the back panel, the shelf above or the front edge.
local shelves,ids = {},{}
local group = {}
function group:place(id,p)
    if p.z> -17 or p.lift<1 then return end
    local b = dofile("assets/objects/"..id.."/manifest.lua").bounds
    local a = math.rad(p.yaw or 0)
    local item = {id=id,x=p.x+b.x*math.cos(a)+b.z*math.sin(a),z=p.z+b.z*math.cos(a)-b.x*math.sin(a),
        r=math.max(b.w,b.d)/2,top=p.lift+b.y+b.h/2,yaw=p.yaw}
    assert(math.abs(b.y-b.h/2)<0.001,id.." does not stand on its base")
    assert(item.top<p.lift+0.49,id.." touches the shelf above")
    assert(item.z-item.r> -17.82 and item.z+item.r< -17.32,id.." leaves the shelf")
    for i=0,3 do
        local post = math.sqrt((item.x+4.05-(i-1.5)*1.38)^2+(item.z+17.42)^2)
        assert(post>item.r+0.023,id.." stands in a post")
    end
    assert(math.abs(item.x+4.05)+item.r<2.07,id.." hangs over the end")
    local shelf = shelves[p.lift] or {}
    for _,other in ipairs(shelf) do
        local gap = math.sqrt((other.x-item.x)^2+(other.z-item.z)^2)-other.r-item.r
        assert(gap>0.004,("%s and %s overlap by %.3f at %.2f"):format(id,other.id,-gap,p.x))
    end
    shelf[#shelf+1] = item
    shelves[p.lift],ids[id] = shelf,true
end
function group:row() end
Finch.furnish(group)
for _,lift in ipairs({1.02,1.58,2.14}) do assert(#shelves[lift]>5,"Empty shelf") end
local kinds = 0
for _ in pairs(ids) do kinds=kinds+1 end
assert(kinds>=6)
print(("Velvet Finch · 3 hollow coupes, clear hands and %d products on the back bar, %d triangles"):format(kinds,mesh.count))
