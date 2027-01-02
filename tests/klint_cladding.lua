-- The lines on plain fields of the villas stay inside their field, in front of it, and vanish with the distance.
-- Every closed villa opens up towards its garden, and far off it shows the same openings.
local Cladding = require("games.linden.klint.breakers.cladding")
local Walls = require("games.linden.klint.breakers.walls")
local Frame = require("games.linden.scenery.city.frame")
local origin = {x=0,y=0,z=0,yaw=0}

local function boxes(detail,draw)
    local list = {}
    local mesh = {box=function(_,x,y,z,w,h,d,_,yaw) list[#list+1] = {x=x,y=y,z=z,w=w,h=h,d=d,yaw=yaw} end}
    draw(Frame.new(mesh,origin,origin,detail))
    return list
end

for _,width in ipairs({0.4,1.8,2.25,4.5}) do
    local function battens(k) Cladding.battens(k,0,1.5,0,width,3,0) end
    local list = boxes(0,battens)
    for i,b in ipairs(list) do
        assert(math.abs(b.x)+b.w/2<width/2 and b.h==3 and b.z+b.d/2>0.03,"batten leaves its field")
        assert(i==1 or b.x-list[i-1].x>0.2,"battens stand too close")
    end
    assert(#boxes(1,battens)==#list and #boxes(2,battens)==0)
end

local block = {x=0,z=0,w=3.5,d=9,low=0,high=6.7}
local joints = boxes(0,function(k) Cladding.formwork(k,block) end)
assert(#joints>3 and #joints<16)
for _,b in ipairs(joints) do
    local over = math.max(b.w,b.d)
    assert(b.y-b.h/2>=block.low and b.y+b.h/2<=block.high and over<=block.d+0.07,"joint leaves its block")
end
assert(#boxes(2,function(k) Cladding.formwork(k,block) end)==0)

local function glazed(b,width,depth,detail)
    local masonry,glass,nothing = 0,0,function() end
    local function rear(z) return z<-depth/2+0.01 end
    local mesh = setmetatable({box=function(_,_,y,z,w,h,_,color)
        if rear(z) and color==b.palette.stone and math.abs(y-1.5)<h/2 then masonry = masonry+w end
        if color==b.palette.glass and w>width-0.1 then glass = glass+w end
    end,triangle=function(_,x1,_,z1,x2,_,_,_,_,_,color)
        if rear(z1) and color==b.palette.glass then glass = glass+math.abs(x2-x1)/2 end
    end},{__index=function() return nothing end})
    Walls.draw(Frame.new(mesh,origin,origin,detail),b,width,depth,b.seed)
    return detail<2 and 1-masonry/width or glass/width
end

local villas = 0
for _,b in ipairs(require("games.linden.klint.oldtown").houses) do
    if b.home=="villa" and b.palette.garden and not b.residents then
        villas = villas+1
        for _,width in ipairs({6.5,9,14}) do
            local near,far = glazed(b,width,11,0),glazed(b,width,11,2)
            assert(near>0.7,b.address.." turns a closed wall to its garden")
            assert(math.abs(near-far)<0.15,b.address.." changes its garden front with the distance "..near.." "..far)
        end
    end
end
assert(villas>60)
print("PASS Breakers cladding · "..villas.." villas open to their gardens")
