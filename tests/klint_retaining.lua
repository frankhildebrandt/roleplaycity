local Feeds = require("games.linden.klint.expressway.feeds")
local Wharf = require("games.linden.klint.expressway.ramps")
local Expressway = require("games.linden.klint.expressway")
local Terrain = require("games.linden.island.terrain")
local Signals = require("games.linden.klint.signals")
local bounds = require("games.linden.klint.plan").bounds
local M = require("games.linden.scenery.materials")
local abs,min,max = math.abs,math.min,math.max
local mast = Signals.at(1008,11856)
local Paint = require("games.linden.klint.expressway.retaining.paint")
local flat = {[Paint.seam]=true}
for _,list in ipairs({Paint.pours,Paint.buffs}) do for _,tone in ipairs(list) do flat[tone]=true end end
local mesh = {}

-- Cost the actual feeder tiles, including the carriageways and guardrails.
function mesh:box() self.count = self.count+12 end
function mesh:tube(_,_,_,_,_,_,_,tip,n) self.count = self.count+n*(tip>0 and 4 or 2) end
function mesh:vertexColors(a,b,c)
    local layer = math.floor(a/0x1000000)
    assert(layer==math.floor(b/0x1000000) and layer==math.floor(c/0x1000000))
    return {a,b,c}
end

-- Project each vertical face in its own outward frame. An edge of either
-- triangle separates disjoint interiors, including triangles sharing a side.
local function cross(p,i,x,y)
    local u,v = p[(i+1)%6+1]-p[i],p[(i+1)%6+2]-p[i+1]
    return u*(y-p[i+1])-v*(x-p[i])
end

local function separate(a,b)
    for i=1,5,2 do
        local best = max(cross(a,i,b[1],b[2]),cross(a,i,b[3],b[4]),cross(a,i,b[5],b[6]))
        if best<1e-9 then return true end
    end
    return false
end

local function covered(wall,x,y)
    for _,p in ipairs(wall) do
        if abs(p.d-wall.depth)<1e-7 then
            if min(cross(p,1,x,y),cross(p,3,x,y),cross(p,5,x,y))>=-1e-8 then return true end
        end
    end
end

-- Compare the visible outlines on a ten-centimetre grid. Layered strokes
-- that cover the same spot count only once.
local function silhouette(middle,far)
    local common,total = 0,0
    for i=0,59 do
        for j=0,29 do
            local x,y = 11862.05+i/10,0.05+j/10
            local a,b = covered(middle,x,y),covered(far,x,y)
            if a or b then total=total+1 end
            if a and b then common=common+1 end
        end
    end
    assert(common>600 and common>0.85*total,"Lost the distant silhouette")
end

local function check(wall)
    assert(wall.ground or wall.foot,"Unbacked wall")
    for i,p in ipairs(wall) do
        if not wall.ground and p.d>wall.depth+1e-7 then
            assert(p.d-wall.depth>=0.00299 and p.d-wall.depth<0.03,"Floating paint")
            for j=1,5,2 do assert(covered(wall,p[j],p[j+1]),"Mark outside the pour") end
        end
        for j=1,i-1 do
            local q = wall[j]
            if abs(p.d-q.d)<0.00299 and p.l<q.r and p.r>q.l then
                assert(separate(p,q) or separate(q,p),"Overlapping paint at "..p[1].." / "..p[2])
            end
        end
    end
end

local function record(key,d,x,y,u,v,a,b)
    local group = mesh.planes[key] or {depth=d}
    mesh.planes[key] = group
    group.depth = min(group.depth,d)
    group.foot = group.foot or min(y,v,b)<0
    assert((u-x)*(b-y)-(a-x)*(v-y)>1e-9,"Collapsed or reversed face")
    group[#group+1] = {x,y,u,v,a,b,d=d,l=min(x,u,a),r=max(x,u,a)}
end

local function leaf(x,y,z)
    y = y-Terrain.height(x,z)
    assert(mesh.detail==0 and y>-1e-9 and y<0.2)
    assert(not Feeds.height(x,z) and not Wharf.height(x,z),"Leaf in the ramp")
    if y<1e-9 then mesh.roots[("%.3f/%.3f"):format(x,z)] = {x=x,z=z} end
end

-- The coloured strokes stay in the last six-metre pour and left of the signal
-- pole from the ashcorner camera.
local function paint(x,y,z)
    assert(x>996.76 and x<996.778 and z>11862.12 and z<11867.9)
    local t = (mast.x-981)/(x-981)
    assert(y>0.14 and y<3 and 11877+t*(z-11877)<mast.z-0.8)
end

-- Paired edges cancel inside a tile. The exposed ends must match across
-- detail levels, including the colour and height of the wet course.
local function edge(x,y,z,axis,tone)
    local key = ("%d/%d/%s/%.3f/%.3f/%.5f/%d"):format(mesh.cx,mesh.cz,axis,x,z,y,tone)
    if mesh.edges[key] then mesh.edges[key]=nil else mesh.edges[key]=true end
end

-- Asphalt and its lines carry vertex colours as well, but belong to the road and not to the wall.
local function roadway(color)
    local layer = type(color)=="table" and color[1]-color[1]%0x1000000
    return layer==M.chalk or layer==M.road
end

function mesh:triangle(x,y,z,u,v,w,a,b,c,color)
    self.count = self.count+1
    if type(color)~="table" and not flat[color] or roadway(color) then return end
    x,u,a = x+self.x,u+self.x,a+self.x
    z,w,c = z+self.z,w+self.z,c+self.z
    if type(color)=="table" then
        if color[1]>=M.leaves and color[1]<M.leaves+0x1000000 then
            assert(abs((u-x)*(c-z)-(a-x)*(w-z))>1e-8,"Folded leaf has no width")
            leaf(x,y,z)
            leaf(u,v,w)
            return leaf(a,b,c)
        end
        if y==0 and v==0 then self.joints[#self.joints+1] = {x=(x+u)/2,z=(z+w)/2} end
    end
    if x>996.76 and x<996.778 and z>11862.14 and z<11867.89 and min(y,v,b)>0.15 and max(y,v,b)<3 then
        paint(x,y,z)
        paint(u,v,w)
        paint(a,b,c)
        local key = table.concat({x,y,z,u,v,w,a,b,c,type(color)=="table" and table.concat(color,"/") or color},",")
        if self.detail%2==0 then self.strokes[key]=true else assert(self.strokes[key],"Unexpected change of paint") end
        self.art[#self.art+1] = {z,y,w,v,c,b,d=0}
    elseif type(color)=="table" then
        assert(self.detail<2 or y<0,"Fine detail beyond LOD 1")
        for _,value in ipairs(color) do assert(value~=M.concrete+0x64978c,"Duplicate mural") end
    end
    if abs(y-v)+abs(y-b)<1e-7 then
        for _,p in ipairs({{x,z},{u,w},{a,c}}) do
            local ground = Terrain.height(p[1],p[2])
            local gap = y-ground
            -- Where the paving ends at a joint, half of the silt reaches past its edge.
            local edge = ground==0 and 0.012 or 0
            assert(gap>0.0029 and gap<0.01+edge,("Silt %.4f m off the ground at %.3f, %.3f"):format(gap,p[1],p[2]))
        end
        return record("ground",y,x,-z,u,-w,a,-c)
    end
    if y<0 then
        local tone = type(color)=="table" and color[v<0 and 2 or 1] or color
        edge(a,b,c,abs(x-u)<1e-7 and "x" or "z",tone)
        self.bases = self.bases+1
    end
    if abs(x-u)+abs(x-a)<1e-7 then
        local s = (v-y)*(c-z)>(w-z)*(b-y) and 1 or -1
        record(("x%.1f/%d"):format(x,s),s*x,-s*z,y,-s*w,v,-s*c,b)
    else
        assert(abs(z-w)+abs(z-c)<1e-7)
        local s = (u-x)*(b-y)>(v-y)*(a-x) and 1 or -1
        record(("z%.1f/%d"):format(z,s),s*z,s*x,y,s*u,v,s*a,b)
    end
end

-- Measure the complete junction, including the two exposed bevel flats of the support.
local function corner(detail)
    local g = {box=mesh.box,tube=mesh.tube,vertexColors=mesh.vertexColors,count=0,marks=0}
    function g:triangle(x,y,z,u,v,w,a,b,c,color)
        self.count = self.count+1
        if type(color)~="table" or roadway(color) or x+1008>994 or min(y,v,b)>0.5 then return end
        self.marks = self.marks+1
        local function point(x,y,z)
            local side = abs(x-991.7105)<1e-6 and abs(z-11856)<0.54
            local front = abs(x-992.35)<0.54 and abs(z-11856.6395)<1e-6
            local flag = abs(y-Terrain.height(x,z)-0.005)<1e-6 and z>11856.63 and z<11856.91
            assert(y>0.15 and y<0.5 and (side or front or flag),"Missed bevel or pavement")
        end
        point(x+1008,y,z+11856)
        point(u+1008,v,w+11856)
        point(a+1008,b,c+11856)
    end
    Expressway.draw(g,{x=1008,z=11856},detail)
    assert((g.marks>0)==(detail==0))
    assert(g.count<=({9711,5159,2611,1294})[detail+1],("Corner LOD %d reached %d triangles"):format(detail,g.count))
end

-- Peak and totals before the retaining work, measured on the unmodified feeders.
local near,middle,far,edges
for detail=0,3 do
    local total,peak,roots = 0,0,0
    mesh.detail,mesh.roots,mesh.art,mesh.bases = detail,{},{depth=0},0
    mesh.edges = {}
    if detail%2==0 then mesh.strokes={} end
    mesh.joints = {}
    mesh.planes = {ground={ground=true,depth=0}}
    for i=math.floor(bounds.left/48),math.ceil(bounds.right/48) do
        for j=math.floor(bounds.top/48),math.ceil(bounds.bottom/48) do
            local cell = {x=i*48,z=j*48}
            mesh.cx,mesh.cz = cell.x,cell.z
            mesh.x,mesh.z,mesh.count = detail==3 and 0 or cell.x,detail==3 and 0 or cell.z,0
            Feeds.draw(mesh,cell,detail)
            total,peak = total+mesh.count,max(peak,mesh.count)
        end
    end
    assert(total<=({91620,62052,30116,13488})[detail+1])
    assert(peak<=({4656,3136,1416,624})[detail+1])
    assert(mesh.bases==2*((detail<2 and 356 or 124)*2+12),"Missing wall or return")
    edges = edges or mesh.edges
    for key in pairs(edges) do assert(mesh.edges[key],"Missing boundary at "..key) end
    for key in pairs(mesh.edges) do assert(edges[key],"Broken wall at "..key) end
    for _,wall in pairs(mesh.planes) do check(wall) end
    for _,root in pairs(mesh.roots) do
        local nearest = math.huge
        for _,p in ipairs(mesh.joints) do nearest=min(nearest,(root.x-p.x)^2+(root.z-p.z)^2) end
        assert(nearest<0.09^2,"Plant detached from joint")
        roots = roots+1
    end
    assert(roots==(detail==0 and 5 or 0))
    if detail==0 then near=#mesh.art end
    if detail==1 then
        middle = mesh.art
        assert(#middle>100 and #middle<near)
    end
    if detail==2 then
        far = #mesh.art
        assert(far<=40)
        silhouette(middle,mesh.art)
    end
    if detail==3 then assert(#mesh.art==far,"Mural changed at the horizon") end
    corner(detail)
    print(("Klint ramps · LOD %d · %d triangles · peak %d · %d plants · %d mural faces")
        :format(detail,total,peak,roots,#mesh.art))
end
