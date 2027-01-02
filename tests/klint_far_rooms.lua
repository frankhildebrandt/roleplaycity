local FarRooms = require("games.linden.klint.far_rooms")
local houses = {hospital=require("games.linden.klint.hospital").glass(),KCPD=require("games.linden.klint.kcpd").glass(),
    townhall=require("games.linden.klint.townhall").glass()}
local count,triangles,renderer = 0,0,{}
local original = Geometry
Geometry = {new=function()
    local mesh = {size=0}
    function mesh:triangle() self.size = self.size+1 end
    function mesh:vertexColors(a) return a end
    function mesh:upload() end
    return mesh
end}
function renderer:draw(mesh) count,triangles = count+1,triangles+mesh.size end
local rooms = FarRooms.new()

local function drawn(house,distance,lamps)
    count,triangles = 0,0
    rooms:draw(renderer,{x=house.x,y=1.7,z=house.z-distance},lamps)
    return count
end

for name,house in pairs(houses) do
    assert(#house.runs>20,name.." lost its glass")
    for _,r in ipairs(house.runs) do
        assert(r.w>1 and r.h>0.5,name.." has an empty run of glass")
        assert((r.x-house.x)*math.sin(r.yaw)+(r.z-house.z)*math.cos(r.yaw)>5,name.." has glass that faces inwards")
    end
end

-- The KCPD and the Old Town Hall stand more than 116 m behind the hospital and show their four groups in every case.
local house = houses.hospital
assert(drawn(house,500,0)==0,"Distant rooms glow by day")
assert(drawn(house,90,1)==8,"Distant rooms cover the real ones up close")
assert(drawn(house,107,1)==10,"The rooms of a house change over at once")
assert(drawn(house,120,1)==12,"Distant rooms stay dark")
assert(triangles<1000,"Distant rooms cost too many triangles")
Geometry = original
print(("Klint · %d triangles light distant rooms"):format(triangles))
