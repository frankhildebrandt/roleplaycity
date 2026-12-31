local M = require("games.linden.scenery.materials")
local public = {x=-5,z=2}
local Sites = {
    {address="14 Civic Avenue", name="KLINT CITY HALL", rooms="hall",
        x=533,z=12003.5,w=35,d=33,h=57,front=-1,top=2,stairs={public},
        face=M.exterior(M.brick)+0x904739,trim=0x23504b,stone=M.concrete+0xdccaaa},
    {address="27 Civic Avenue", name="KLINT COURTHOUSE", rooms="court",
        x=629,z=11949.5,w=35,d=31,h=49,front=1,top=2,stairs={public,{x=10,z=-5.5}},
        face=M.exterior(M.concrete)+0xc6b79f,trim=0x303743,stone=M.concrete+0x9a9287},
    {address="1 Chain Street", name="Casa del Sol", rooms="shelter",
        x=-244,z=11757,w=17.9,d=32,h=26,front=1,top=1,stairs={public},
        face=M.exterior(M.plaster)+0xe9a456,trim=0x146866,stone=M.plaster+0xffedc4},
}
Sites.pitch, Sites.slab = 4.5, 0.25
Sites.ceiling = Sites.pitch-Sites.slab
for i,s in ipairs(Sites) do
    s.y,s.yaw,s.id = 0.09,0,16110000+(i-1)*1000
end

function Sites.at(x,z)
    for _,s in ipairs(Sites) do
        if math.abs(x-s.x)<=s.w/2 and math.abs(z-s.z)<=s.d/2 then return s end
    end
end

return Sites
