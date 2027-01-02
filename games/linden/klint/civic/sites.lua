local M = require("games.linden.scenery.materials")
local public = {x=-5,z=2}
local Sites = {
    {address="14 Civic Avenue", name="KLINT CITY HALL", rooms="hall",
        x=533,z=12003.5,w=35,d=33,h=57,front=-1,top=2,stairs={public},
        face=M.exterior(M.brick)+0x904739,trim=0x23504b,stone=M.concrete+0xdccaaa,
        ashlar=M.exterior(M.concrete)+0xd9d1c0,soot=M.exterior(M.brick)+0x4c2c27,cap=M.iron+0x74a290,
        finish={wall=0xe3dac2,trim=0xb59961,panel=0x6f4b32,base=0x33241b,floor=0xa3977f,joint=0x857a65,ceiling=0xe4ddca}},
    {address="27 Civic Avenue", name="KLINT COURTHOUSE", rooms="court",
        x=629,z=11949.5,w=35,d=31,h=49,front=1,top=2,stairs={public,{x=10,z=-5.5}},
        face=M.exterior(M.concrete)+0xc9c2b3,trim=0x303743,stone=M.concrete+0x9a9287,
        ashlar=M.exterior(M.concrete)+0xb5ad9d,soot=M.exterior(M.concrete)+0x6e675c,cap=M.exterior(M.concrete)+0xb5ad9d,
        finish={wall=0xd6d1c4,trim=0xb59961,panel=0x54382a,base=0x22252b,floor=0x8c877c,joint=0x6d695f,ceiling=0xdcd8cc}},
    {address="1 Chain Street", name="Casa del Sol", rooms="shelter",
        x=-244,z=11757,w=17.9,d=32,h=26,front=1,top=1,stairs={public},
        face=M.exterior(M.plaster)+0xe9a456,trim=0x146866,stone=M.plaster+0xffedc4,
        finish={wall=0xf0dfb4,trim=0xd99a4e,panel=0x2f8580,base=0x1c4d4b,floor=0xb07f57,joint=0x8f6544,ceiling=0xeee6d2}},
    require("games.linden.klint.townhall.site").house,
}
Sites.pitch, Sites.slab = 4.5, 0.25
Sites.ceiling = Sites.pitch-Sites.slab
for i,s in ipairs(Sites) do
    s.y,s.yaw,s.id = s.y or 0.09,0,16110000+(i-1)*1000
end

function Sites.at(x,z)
    for _,s in ipairs(Sites) do
        if math.abs(x-s.x)<=s.w/2 and math.abs(z-s.z)<=s.d/2 then return s end
    end
end

return Sites
