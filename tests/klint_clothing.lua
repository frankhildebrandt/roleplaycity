if not ... then package.path = "./?.lua;./?/init.lua;" .. package.path end

local Frame = require("games.linden.scenery.city.frame")
local Game = require("games.linden")
local M = require("games.linden.scenery.materials")
local bounds = require("games.linden.klint.plan").bounds
local stand = require("games.linden.klint.furniture.market").clothing
local width,depth,height = unpack(stand)
local origin = {x=0,y=0,z=0,yaw=0}
local pitch,shelf,rail = 0.612,0.196,1.865
local oak,cream,lining = M.planks+0x76513a,0xd7c5a5,M.wear+0xb5a589
local min,max,abs = math.min,math.max,math.abs

-- Coats and stock are wool, lining and buttons stay plain.
local function dyed(color)
    local material = color-color%0x1000000
    return material==M.wool or material==M.wear
end

local function woollen(color)
    return color-color%0x1000000==M.wool
end

-- Grow the recorded bounds by one point.
local function include(b,x,y,z)
    b.left,b.right = min(b.left or x,x),max(b.right or x,x)
    b.low,b.high = min(b.low or y,y),max(b.high or y,y)
    b.back,b.front = min(b.back or z,z),max(b.front or z,z)
end

-- Record one stand. Bounds are only needed for the shelf, the matte cloth and the wire of the hangers.
local function build(seed,detail,painted)
    local g = {count=0,coats={},garments={},wires={},shelf={},collars={},shells=0}
    local function inside(x,y,z)
        assert(abs(x)<=width/2+0.001 and abs(z)<=depth/2+0.04 and y>=-0.001 and y<=height+0.03,"Outside the stand")
    end
    function g:hem() end
    function g:vertexCount() return 3*self.count end
    function g:box(x,y,z,w,h,d,color)
        self.count = self.count+12
        if woollen(color) then self.shells = self.shells+1 end
        if color~=oak or y>shelf then return end
        include(self.shelf,x-w/2,y-h/2,z-d/2)
        include(self.shelf,x+w/2,y+h/2,z+d/2)
    end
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
        local function mark(part)
            include(part,x,y,z)
            include(part,u,v,w)
            include(part,a,b,c)
        end
        if (color==cream or color==lining) and max(y,v,b)<1.7 then
            local i = math.floor((x+u+a)/3/pitch+0.5)
            self.collars[i] = (self.collars[i] or 0)+nz
        end
        if color==oak and max(y,v,b)<shelf+0.001 then mark(self.shelf) end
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
                last = {color=color,pile=i}
                self.garments[#self.garments+1] = last
            end
            mark(last)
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

-- Merge the garments of each pile into one outline and keep the colours from bottom to top.
local function outlines(g)
    local piles = {}
    for _,item in ipairs(g.garments) do
        local p = piles[item.pile] or {colors={}}
        include(p,item.left,item.low,item.back)
        include(p,item.right,item.high,item.front)
        p.colors[#p.colors+1] = item.color
        if item.high==p.high then p.top = item.color end
        piles[item.pile] = p
    end
    return piles
end

local function mean(colors,unit)
    local sum = 0
    for _,color in ipairs(colors) do sum = sum+math.floor(color/unit)%256 end
    return sum/#colors
end

-- The mesh changes while the shelf is in plain view, so its outline and colours must carry over.
local function carried(near,far)
    for side,value in pairs(near.shelf) do
        assert(abs(far.shelf[side]-value)<0.001,"Shelf changes its "..side)
    end
    local before,after = outlines(near),outlines(far)
    for i = -2,2 do
        assert(near.collars[i]*far.collars[i]>0,"Collar jumps to the back")
        local a,b = before[i],after[i]
        assert(abs(a.high-b.high)<0.0005 and abs(a.low-b.low)<0.0005,"Pile changes its height")
        for _,side in ipairs({"left","right","back","front"}) do
            assert(abs(a[side]-b[side])<0.03,"Pile changes its "..side)
        end
        local lid,wall
        for _,item in ipairs(far.garments) do
            if item.pile==i and item.low==item.high then lid = item.color end
            if item.pile==i and item.low<item.high then wall = item.color end
        end
        assert(lid==a.top and woollen(lid) and woollen(wall),"Pile changes its colour")
        for unit = 0,2 do
            assert(abs(mean({wall},256^unit)-mean(a.colors,256^unit))<=0.5,"Pile changes its tone")
        end
    end
end

-- Tiles switch by the distance to their centre, 38 m at standard detail. These stands lie at the edge, so the first
-- change can happen 22 m away. The shelf and five open blocks cost 62 triangles there on top of the former 846, less
-- five for the collars that used to show on the back of each coat.
-- The next stage starts beyond 81 m and stays bare.
local stands = 0
require("engine.world").new(Game.layout).grid:visit(bounds.left,bounds.top,bounds.right,bounds.bottom,function(cell)
    for _,item in ipairs(cell.furniture or {}) do
        if item.kind=="clothing" then
            local near,far = build(item.seed,0),build(item.seed,1)
            piled(near)
            hung(near)
            varied(near)
            carried(near,far)
            assert(far.count==903,far.count)
            assert(near.shells==0 and far.shells==15,"Coats change their cloth")
            for detail = 2,3 do
                local bare = build(item.seed,detail)
                assert(bare.count==612 and bare.shells==15 and #bare.garments==0 and not next(bare.shelf))
            end
            stands = stands+1
        end
    end
end)
assert(stands==20,stands)

-- Painted shades must not change the shape.
local painted = build(10,0,true)
assert(painted.count==build(10,0).count and painted.shades>0)
print(("Klint · %d clothing stands · %d triangles nearby, 903 and 612 from afar"):format(stands,peak))
