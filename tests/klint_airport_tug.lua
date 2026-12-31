local Game = require("games.linden")
local Frame = require("games.linden.scenery.city.frame")
local Cart = require("games.linden.klint.airport.airfield.cart")
local Luggage = require("games.linden.klint.airport.airfield.luggage")
local tug = require("games.linden.klint.airport.airfield.tug")
local world = require("engine.world").new(Game.layout)
local grid = world.grid
local cell = grid:get(grid:index(110),grid:index(13120))

-- Expand every primitive as the renderer does, with the same number of triangles.
local Mesh = {}
Mesh.__index = Mesh

function Mesh.new() return setmetatable({},Mesh) end
function Mesh:triangles() return #self end
function Mesh:vertexCount() return 3*#self end

function Mesh:smooth(degrees,first)
    assert(degrees>0 and degrees<=90 and first>=0 and first<#self)
end

function Mesh:triangle(x,y,z,u,v,w,p,q,r,color)
    assert(color>=0 and color<2^32 and x+y+z+u+v+w+p+q+r<math.huge)
    local a,b,c,d,e,f = u-x,v-y,w-z,p-x,q-y,r-z
    local area = (b*f-c*e)^2+(c*d-a*f)^2+(a*e-b*d)^2
    assert(area>1e-14,"Degenerate triangle")
    self[#self+1] = {{x,y,z},{u,v,w},{p,q,r}}
end

local function quad(mesh,a,b,c,d,color)
    mesh:triangle(a[1],a[2],a[3],b[1],b[2],b[3],c[1],c[2],c[3],color)
    mesh:triangle(a[1],a[2],a[3],c[1],c[2],c[3],d[1],d[2],d[3],color)
end

function Mesh:box(x,y,z,w,h,d,color,yaw)
    assert(w>0 and h>0 and d>0)
    local c,s,p = math.cos(yaw),math.sin(yaw),{}
    for i=0,7 do
        local u,v,t = (i%2-0.5)*w,(math.floor(i/2)%2-0.5)*h,(math.floor(i/4)-0.5)*d
        p[i] = {x+u*c+t*s,y+v,z+t*c-u*s}
    end
    for _,f in ipairs({{1,3,7,5},{0,4,6,2},{2,6,7,3},{0,1,5,4},{4,5,7,6},{0,2,3,1}}) do
        quad(self,p[f[1]],p[f[2]],p[f[3]],p[f[4]],color)
    end
end

function Mesh:tube(x,y,z,u,v,w,r,tip,sides,color)
    local dx,dy,dz = u-x,v-y,w-z
    local length = math.sqrt(dx*dx+dy*dy+dz*dz)
    assert(length>0 and r>0 and tip>0 and sides>=3)
    dx,dy,dz = dx/length,dy/length,dz/length
    local ax,ay,az = math.abs(dx),math.abs(dy),math.abs(dz)
    local e = {0,0,1}
    if ax<=ay and ax<=az then e = {1,0,0} elseif ay<=az then e = {0,1,0} end
    local a,b,c = dy*e[3]-dz*e[2],dz*e[1]-dx*e[3],dx*e[2]-dy*e[1]
    local scale = math.sqrt(a*a+b*b+c*c)
    a,b,c = a/scale,b/scale,c/scale
    local f,g,h = dy*c-dz*b,dz*a-dx*c,dx*b-dy*a
    local function ring(px,py,pz,radius,i)
        local q,s = radius*math.cos(2*math.pi*i/sides),radius*math.sin(2*math.pi*i/sides)
        return {px+a*q+f*s,py+b*q+g*s,pz+c*q+h*s}
    end
    for i=1,sides do
        local p,q,s,t = ring(x,y,z,r,i-1),ring(x,y,z,r,i),ring(u,v,w,tip,i),ring(u,v,w,tip,i-1)
        self:triangle(x,y,z,q[1],q[2],q[3],p[1],p[2],p[3],color)
        self:triangle(u,v,w,t[1],t[2],t[3],s[1],s[2],s[3],color)
        quad(self,p,q,s,t,color)
    end
end

-- One hidden gear knob is the only oval. Its box holds as many triangles.
function Mesh:oval(x,y,z,a,b,c,sides,color)
    assert(sides==6)
    self:box(x,y,z,2*a,2*b,2*c,color,0)
    self:box(x,y,z,2*a,2*b,2*c,color,0)
end

local function record(draw,detail,site)
    local mesh = Mesh.new()
    draw(Frame.new(mesh,site and cell or {x=0,z=0},site or {x=0,y=0,z=0,yaw=0},detail))
    return mesh
end

local function bounds(mesh)
    local lo,hi = {math.huge,math.huge,math.huge},{-math.huge,-math.huge,-math.huge}
    for _,t in ipairs(mesh) do
        for _,p in ipairs(t) do
            for i=1,3 do lo[i],hi[i] = math.min(lo[i],p[i]),math.max(hi[i],p[i]) end
        end
    end
    return lo,hi
end

-- The train keeps its place, its heading and its single collision box.
local train
for _,p in ipairs(cell.airfield) do
    if p.x==110 and p.z==13120 then
        assert(not train)
        train = p
    end
end
assert(train and train.y==0 and train.yaw==math.rad(-9) and #train.args==0)
local solid
for _,b in ipairs(cell.solids) do
    if b.x==110 and b.z==13120 then
        assert(not solid)
        solid = b
    end
end
assert(solid.w==9.3 and solid.d==1.59 and solid.h==1.97 and solid.y==0 and solid.volume)
assert(solid.cos==math.cos(train.yaw) and solid.sin==math.sin(train.yaw))

-- Height of the pavement below a point, from the parts that really surround the train.
local function pavement(detail)
    local mesh = Mesh.new()
    for _,p in ipairs(cell.airfield) do
        if p~=train then p.draw(Frame.new(mesh,cell,p,detail),unpack(p.args)) end
    end
    return function(x,z)
        local top = -math.huge
        for _,t in ipairs(mesh) do
            local a,b,c = t[1],t[2],t[3]
            local function side(p,q) return (q[1]-p[1])*(z-p[3])-(q[3]-p[3])*(x-p[1]) end
            local u,v,w = side(a,b),side(b,c),side(c,a)
            local inside = math.min(u,v,w)>=0 or math.max(u,v,w)<=0
            if inside and a[2]==b[2] and b[2]==c[2] then top = math.max(top,a[2]) end
        end
        return top
    end
end

-- Every wheel stands on a flat patch at the height of the slab. Nothing else reaches the ground.
local function contact(mesh,detail)
    local height,found = pavement(detail),0
    local c,s = math.cos(train.yaw),math.sin(train.yaw)
    local touching = {}
    for _,t in ipairs(mesh) do
        for _,p in ipairs(t) do
            assert(p[2]>0.021-1e-6,"A part sinks into the apron")
            if p[2]<0.021+1e-6 then touching[#touching+1] = p end
        end
    end
    local function wheel(u,v)
        local x,z = train.x-cell.x+u*c+v*s,train.z-cell.z+v*c-u*s
        local slab = height(x,z)
        assert(slab>=0.021 and slab<=0.025,"No slab below a wheel")
        local lo,hi = math.huge,-math.huge
        for i=#touching,1,-1 do
            local p = touching[i]
            if (p[1]-x)^2+(p[3]-z)^2<0.2^2 then
                local along = (p[1]-x)*c-(p[3]-z)*s
                lo,hi = math.min(lo,along),math.max(hi,along)
                table.remove(touching,i)
            end
        end
        assert(lo<-0.03 and hi>0.03 and math.abs(lo+hi)<1e-6,"A wheel floats above the apron")
        found = found+1
    end
    for v=-1,1,2 do
        for _,u in ipairs({-4.17,-2.59}) do wheel(u,v*0.612) end
        for _,u in ipairs({-0.82,0.82,2.51,4.15}) do wheel(u,v*0.6) end
    end
    assert(found==12 and #touching==0)
end

local limits = {19500,6900,752}
local previous,near = math.huge
for detail=0,3 do
    local mesh = record(train.draw,detail,train)
    if detail==3 then
        assert(#mesh==0)
    else
        assert(#mesh<=limits[detail+1] and #mesh<previous,detail..": "..#mesh)
        previous = #mesh
        contact(mesh,detail)
        local lo,hi = bounds(record(train.draw,detail))
        assert(lo[1]>=-solid.w/2 and hi[1]<=solid.w/2 and lo[3]>=-solid.d/2 and hi[3]<=solid.d/2 and hi[2]<=solid.h)
        near = near or {lo,hi}
        for i=1,3 do
            local slack = detail==1 and 0.03 or 0.12
            local jump = math.max(math.abs(lo[i]-near[1][i]),math.abs(hi[i]-near[2][i]))
            assert(jump<slack,"The outline jumps at "..detail)
        end
        print(("Baggage train at detail %d: %d triangles"):format(detail,#mesh))
    end
end

-- Does an edge pass through a triangle? Faces that only touch do not count.
local function pierces(p,q,t)
    local a,b,c = t[1],t[2],t[3]
    local e,f,g = b[1]-a[1],b[2]-a[2],b[3]-a[3]
    local h,i,j = c[1]-a[1],c[2]-a[2],c[3]-a[3]
    local nx,ny,nz = f*j-g*i,g*h-e*j,e*i-f*h
    local size = nx*nx+ny*ny+nz*nz
    local length = math.sqrt(size)
    local from = ((p[1]-a[1])*nx+(p[2]-a[2])*ny+(p[3]-a[3])*nz)/length
    local to = ((q[1]-a[1])*nx+(q[2]-a[2])*ny+(q[3]-a[3])*nz)/length
    if from*to>=0 or math.min(math.abs(from),math.abs(to))<1e-5 then return false end
    local r = from/(from-to)
    local x,y,z = p[1]+r*(q[1]-p[1])-a[1],p[2]+r*(q[2]-p[2])-a[2],p[3]+r*(q[3]-p[3])-a[3]
    local u = ((y*j-z*i)*nx+(z*h-x*j)*ny+(x*i-y*h)*nz)/size
    local v = ((f*z-g*y)*nx+(g*x-e*z)*ny+(e*y-f*x)*nz)/size
    return u>1e-6 and v>1e-6 and u+v<1-1e-6
end

local function box(t)
    local lo,hi = bounds({t})
    return {t=t,lo=lo,hi=hi}
end

local function apart(first,second,name)
    local lo,hi = bounds(second)
    local others = {}
    for _,t in ipairs(second) do others[#others+1] = box(t) end
    local function overlap(a,low,high)
        for i=1,3 do if a.hi[i]<low[i] or a.lo[i]>high[i] then return false end end
        return true
    end
    for _,t in ipairs(first) do
        local a = box(t)
        if overlap(a,lo,hi) then
            for _,b in ipairs(others) do
                if overlap(a,b.lo,b.hi) then
                    for i=1,3 do
                        assert(not pierces(t[i],t[i%3+1],b.t) and not pierces(b.t[i],b.t[i%3+1],t),name)
                    end
                end
            end
        end
    end
end

-- Shared area of two triangles seen from above, as a convex ring of X and Z.
local function shared(first,second)
    local ring = {{first[1][1],first[1][3]},{first[2][1],first[2][3]},{first[3][1],first[3][3]}}
    local a,b,c = second[1],second[2],second[3]
    local turn = (b[1]-a[1])*(c[3]-a[3])-(b[3]-a[3])*(c[1]-a[1])
    for i=1,3 do
        local p,q,rest = second[i],second[i%3+1],{}
        local function side(v) return turn*((q[1]-p[1])*(v[2]-p[3])-(q[3]-p[3])*(v[1]-p[1])) end
        for j,v in ipairs(ring) do
            local w = ring[j%#ring+1]
            local from,to = side(v),side(w)
            if from>=0 then rest[#rest+1] = v end
            if from*to<0 then
                local r = from/(from-to)
                rest[#rest+1] = {v[1]+r*(w[1]-v[1]),v[2]+r*(w[2]-v[2])}
            end
        end
        ring = rest
    end
    return ring
end

-- Faces that look up or down, with their height as a plane over X and Z.
local function level(mesh,up)
    local faces = {}
    for _,t in ipairs(mesh) do
        local a,b,c = t[1],t[2],t[3]
        local d,e,f,g,h,i = b[1]-a[1],b[2]-a[2],b[3]-a[3],c[1]-a[1],c[2]-a[2],c[3]-a[3]
        local ny = f*g-d*i
        if ny*up>1e-9 then
            local sx,sz = -(e*i-f*h)/ny,-(d*h-e*g)/ny
            faces[#faces+1] = {t=t,height=function(p) return a[2]+sx*(p[1]-a[1])+sz*(p[2]-a[3]) end}
        end
    end
    return faces
end

-- Smallest gap between a load and its support, measured on the real faces, and how far the contact reaches along X.
local function rest(load,support)
    local gap,first,last = math.huge,math.huge,-math.huge
    local tops = level(support,1)
    for _,a in ipairs(level(load,-1)) do
        for _,b in ipairs(tops) do
            local ring = shared(a.t,b.t)
            local touching = #ring>2
            for _,p in ipairs(ring) do
                local space = a.height(p)-b.height(p)
                -- Faces above the load, such as the canopy of the cart, carry nothing. Cuts are checked separately.
                if space>-1e-6 then gap = math.min(gap,math.abs(space)) end
                touching = touching and math.abs(space)<1e-6
            end
            if touching then
                for _,p in ipairs(ring) do first,last = math.min(first,p[1]),math.max(last,p[1]) end
            end
        end
    end
    return gap,first,last
end

-- Vehicles only meet in the coupling, and the pieces of luggage neither cut each other nor the cart.
for detail=0,1 do
    local cart = record(Cart.draw,detail)
    apart(record(function(k) tug(k:at(-3.33,0,0)) end,detail),cart,"The tug cuts the first cart")
    apart(record(function(k) Cart.draw(k:at(3.33,0,0)) end,detail),cart,"The carts cut each other")
    local pieces = {}
    for i,p in ipairs(Luggage.pieces) do
        pieces[i] = record(function(k) p.draw(k:at(p.x,Cart.deck+p.y,p.z,p.angle)) end,detail)
        local lo = bounds(pieces[i])
        assert(math.abs(lo[2]-Cart.deck-p.y)<1e-6,"Luggage "..i.." floats")
        apart(pieces[i],cart,"Luggage "..i.." cuts the cart")
        for j=1,i-1 do apart(pieces[i],pieces[j],"Luggage "..i.." cuts luggage "..j) end
        local volume = 0
        for _,t in ipairs(pieces[i]) do
            local a,b,c = t[1],t[2],t[3]
            volume = volume+a[1]*(b[2]*c[3]-b[3]*c[2])+a[2]*(b[3]*c[1]-b[1]*c[3])+a[3]*(b[1]*c[2]-b[2]*c[1])
        end
        assert(volume/6>0.03 and volume/6<0.14,"Luggage "..i.." is inside out")
    end
    -- Trolley and case stand on the deck at both ends. The bag lies on both straps of the case.
    for i,support in ipairs({cart,cart,pieces[2]}) do
        local gap,first,last = rest(pieces[i],support)
        print(("Luggage %d at detail %d: gap %.3f mm, contact over %.2f m"):format(i,detail,1000*gap,last-first))
        assert(gap<1e-6 and last-first>({0.3,0.4,0.4})[i],"Luggage "..i.." has no even support")
    end
end
