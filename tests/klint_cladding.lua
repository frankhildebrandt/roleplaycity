-- The lines on plain fields of the villas stay inside their field, in front of it, and vanish with the distance.
local Cladding = require("games.linden.klint.breakers.cladding")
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
print("PASS Breakers cladding")
