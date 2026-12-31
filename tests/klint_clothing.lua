if not ... then package.path = "./?.lua;./?/init.lua;" .. package.path end

local Frame = require("games.linden.scenery.city.frame")
local M = require("games.linden.scenery.materials")
local stand = require("games.linden.klint.furniture.market").clothing
local width,depth,height = unpack(stand)
local origin = {x=0,y=0,z=0,yaw=0}
local pitch,shelf,rail = 0.612,0.196,1.865
local min,max,abs = math.min,math.max,math.abs

-- Coats and stock are wool, lining and buttons stay plain.
local function dyed(color)
    local material = color-color%0x1000000
    return material==M.wool or material==M.wear
end

-- Record one stand. Bounds are only needed for the matte cloth and the wire of the hangers.
local function build(seed,detail,painted)
    local g = {count=0,coats={},garments={},wires={}}
    local function inside(x,y,z)
        assert(abs(x)<=width/2+0.001 and abs(z)<=depth/2+0.04 and y>=-0.001 and y<=height+0.03,"Outside the stand")
    end
    function g:hem() end
    function g:vertexCount() return 3*self.count end
    function g:box() self.count = self.count+12 end
    function g:tube(x,y,z,u,v,w,r,tip,n)
        self.count = self.count+n*(tip>0 and 4 or 2)
        if r==0.005 then self.wires[#self.wires+1] = {y=y,z=z,v=v,w=w} end
    end
    if painted then
        function g:vertexColors(a,b,c)
            assert(dyed(a) and dyed(b) and dyed(c))
            self.shades = (self.shades or 0)+(a~=b and 1 or 0)
            return a
        end
    end
    function g:triangle(x,y,z,u,v,w,a,b,c,color)
        self.count = self.count+1
        local nx,ny,nz = (v-y)*(c-z)-(w-z)*(b-y),(w-z)*(a-x)-(u-x)*(c-z),(u-x)*(b-y)-(v-y)*(a-x)
        assert(nx*nx+ny*ny+nz*nz>1e-14,"Collapsed face")
        inside(x,y,z)
        inside(u,v,w)
        inside(a,b,c)
        if not dyed(color) then return end
        local low,high = min(y,v,b),max(y,v,b)
        local i = math.floor((x+u+a)/3/pitch+0.5)
        if high>0.41 then
            local edge = max(abs(x-i*pitch),abs(u-i*pitch),abs(a-i*pitch))
            assert(edge<pitch/2-0.01,"Coats touch each other")
            local coat = self.coats[i] or {low=low,shape={}}
            coat.low = min(coat.low,low)
            coat.shape[#coat.shape+1] = ("%.4f %.4f"):format(y,v)
            self.coats[i] = coat
        else
            local last = self.garments[#self.garments]
            if not last or last.color~=color or last.pile~=i then
                last = {color=color,pile=i,low=low,high=high}
                self.garments[#self.garments+1] = last
            end
            last.low,last.high = min(last.low,low),max(last.high,high)
        end
    end
    stand.draw(Frame.new(g,origin,origin,detail),{seed=seed})
    return g
end

-- Every garment sinks a millimetre into its support, so no light shows between them.
local function piled(g)
    local support,piles = shelf,0
    for _,item in ipairs(g.garments) do
        if abs(item.low-0.195)<1e-6 then support,piles = shelf,piles+1 end
        assert(item.low<support and item.low>support-0.0015,"Loose garment")
        support = item.high
    end
    assert(piles==5 and #g.garments==12)
end

-- The wire touches the rail from above and never cuts through it.
local function hung(g)
    local top = 0
    for _,p in ipairs(g.wires) do
        for i = 0,8 do
            local y,z = p.y+(p.v-p.y)*i/8,p.z+(p.w-p.z)*i/8
            assert(math.sqrt((y-rail)^2+z*z)>0.0365,"Wire inside the rail")
            top = max(top,y)
        end
    end
    assert(#g.wires==30 and abs(top-rail-0.037)<0.001,"Hanger off the rail")
end

local function varied(g)
    local seen = {}
    for i = -2,2 do
        local coat = g.coats[i]
        assert(coat.low>0.44,"Hem on the folded stock")
        local shape = table.concat(coat.shape," ")
        assert(not seen[shape],"Identical coats")
        seen[shape] = true
    end
end

local peak = 0
for seed = 0,419 do
    local near = build(seed,0)
    piled(near)
    hung(near)
    varied(near)
    peak = max(peak,near.count)
end
assert(peak<=3500,peak)

-- The distant stages keep their boxes. Painted shades must not change the shape.
for detail,count in ipairs({846,612,612}) do assert(build(10,detail).count==count,detail) end
local painted = build(10,0,true)
assert(painted.count==build(10,0).count and painted.shades>0)
print(("Klint · clothing stand · %d triangles nearby, 846 and 612 from afar"):format(peak))
