local Lanes = require("games.linden.klint.lanes")
local Frame = require("games.linden.scenery.city.frame")
local Kit = require("games.linden.scenery.buildings.kit")
local design = require("games.linden.klint.oldtown.design")
local portals = require("games.linden.klint.oldtown.portals")
local plinth = require("games.linden.klint.oldtown.plinth")
local patches = require("games.linden.klint.houses.patches")
local mend = require("games.linden.klint.wear.masonry")
local M = require("games.linden.scenery.materials")
local abs = math.abs
local function ignore() end
local mesh = {box=ignore,tube=ignore,triangle=ignore,hem=ignore,vertexCount=ignore}
local plants,wet,peak,bevels = 0,0,0,0

-- Find the actual outlet on this elevation before inspecting its splash marks.
local function check(b)
    local _,p = design(b)
    local k = Frame.new(mesh,b,b,0)
    local wall,pipe,stain,n = b.d/2,nil,false,0
    local posts = {}
    k.b,k.panel = b,Kit.panel
    function k:post(x,y,z,r)
        if y<0.3 then posts[#posts+1]={x,z,r} end
        if r==0.077 then
            assert(abs(z-wall-0.29)<1e-6)
            pipe=x
        end
    end
    if not b.shop then portals(k,b,p,b.w,wall,0) end
    local keep = b.shop or b.wharf or b.address:sub(-5)==" Rear"
    local function point(x,y,z)
        assert(y<=0.444 and z>wall and z<wall+0.52,b.address)
        if abs(z-wall-0.195)<1e-6 then
            assert(pipe and abs(x-pipe)<0.19 and not keep,b.address)
            if y==0 or y==0.172 then
                local ground = Lanes.lift(b.x+x*b.cos+z*b.sin,b.z-x*b.sin+z*b.cos)
                assert(abs(y-ground)<1e-6,b.address)
            end
            stain=true
        elseif y==0.176 then
            local ground = Lanes.lift(b.x+x*b.cos+z*b.sin,b.z-x*b.sin+z*b.cos)
            assert(abs(y-ground-0.004)<1e-6 and not keep,b.address)
            if z>wall+0.19 then assert(pipe and abs(x-pipe)<0.16,b.address) end
        end
        if not keep and p.entrance=="workshop" then assert(abs(x)>b.w*0.29+0.82,b.address) end
    end
    function k:tri(x,y,z,u,v,w,a,c,d)
        local ny = (w-z)*(a-x)-(u-x)*(d-z)
        local nz = (u-x)*(c-y)-(v-y)*(a-x)
        assert(ny>=0 and nz>=0 and ny+nz>0,b.address)
        if ny>0 and nz>0 then
            assert(not keep and math.min(y,v,c)>0.39 and math.max(z,w,d)<wall+0.072,b.address)
            bevels=bevels+1
        end
        point(x,y,z)
        point(u,v,w)
        point(a,c,d)
        n=n+1
    end
    function mesh:plant(x,y,z,h)
        assert(not self.root and not keep and h<0.13)
        assert(abs(y-Lanes.lift(b.x+x,b.z+z))<1e-6,b.address)
        self.root=true
    end
    function mesh:grass(x,y,z,seed,h,count)
        assert(self.root)
        -- Allow the full span of the longest blade emitted by Geometry::grass.
        local r = h*(0.18+(count-1)*0.069)
        local u,v = x*b.cos-z*b.sin,x*b.sin+z*b.cos
        assert(v-r>wall+0.065 and abs(u)+r<b.w/2-0.42,b.address)
        for _,post in ipairs(posts) do
            assert((u-post[1])^2+(v-post[2])^2>(r+post[3])^2,b.address)
        end
        n=n+2*count
        plants=plants+1
    end
    function mesh:still() self.root=nil end
    plinth(k,b,p)
    assert(not mesh.root and n<=54 and (not b.shop or n==0),b.address)
    if stain then wet=wet+1 end
    peak=math.max(peak,n)
    n=0
    for level=1,3 do
        k.detail=level
        plinth(k,b,p)
        assert(n==0,b.address)
    end
end

for _,b in ipairs(require("games.linden.klint.oldtown").houses) do
    if not b.home and not b.shed then check(b) end
end
assert(plants>0 and wet>0 and bevels>0)

-- Hold the lot and tint fixed. The substrate determines the repair, regardless of the exterior shader.
local function repair(material)
    local colors = {}
    local function triangle(_,x,y,z,u,v,w,a,c,d,color) colors[#colors+1] = color end
    mend({tri=triangle,detail=0},0,0.3,1,35,2,material+0x805f43)
    assert(#colors>0)
    return table.concat(colors,",")
end
local seen = {}
for _,material in ipairs({M.brick,M.salt,M.iron,M.plaster,M.concrete}) do
    local mark = repair(material)
    assert(not seen[mark],"Different substrates received the same repair")
    seen[mark] = true
    if material~=M.salt and material~=M.iron then assert(repair(M.exterior(material))==mark) end
end

-- The last bay of this tenement alternates between a shutter and a window.
for seed=0,139 do
    local b = {seed=seed,style="tenement",w=17.9,d=14}
    local side = seed%2==0 and 1 or -1
    for level=0,3 do
        local n,stain = 0,false
        local k = {box=ignore,panel=ignore,tube=ignore,detail=level}
        function k:tri(x,y,z,u,v,w,a,c,d)
            assert(z==w and w==d and (u-x)*(c-y)>(v-y)*(a-x))
            if z<7 then
                assert(abs(z-6.925)<1e-6 and abs(x-side*(b.w/2-0.28))<0.19)
                stain=true
            end
            n=n+1
        end
        patches(k,b,2,true)
        assert(stain==(level==0 and (seed+2+side)%7~=0))
        assert(n<42 and (level==0 or n==0))
    end
end

-- A meter needs a blind bay and must reach the wall behind the street line.
for count=0,1 do
    local b = {seed=3,style="loft",w=count==0 and 11.6 or 14,d=14}
    local k = {panel=ignore,tri=ignore,detail=0}
    local meter = false
    function k:box(x,y,z,w,h,d)
        if h~=0.7 then return end
        assert(abs(x)-w/2>2.8 and z-d/2<=b.d/2-0.12 and z+d/2>b.d/2)
        meter=true
    end
    patches(k,b,count,false)
    assert(meter==(count==0))
end
print(("Klint · %d splashed piers, %d shoots, at most %d plinth triangles"):format(wet,plants,peak))
