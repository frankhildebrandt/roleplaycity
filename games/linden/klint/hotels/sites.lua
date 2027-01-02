local M = require("games.linden.scenery.materials")
local metal = M.iron
-- The coat holds the colours of the facade above the canopy and may raise its sills. A fascia carries the name this far
-- in front of the wall, clear of the ribs.
local Sites = {
    {name="Porter Inn", address="20 Pilot Avenue", x=571,z=12290,w=36,d=30,h=90,
        decor={wall=0xefe6d2,ceiling=0xf0ebdf,crown=0xf4efe2,panel=0x7a4a34,raised=0x8a5740,base=0x4a2c20,floor=0xbfa985,tile=0x9a7656},
        rooms=12, podium=18, rows=22, first=21, tint=0x9b412e, trim=0xffce84, face=0xb9a18a, wood=0x976646,
        coat={wall=M.exterior(M.brick)+0x8c6350,spandrel=M.exterior(M.brick)+0x845d4b,bars=0x5a3a2e,trim=M.concrete+0xded2ba}},
    {name="The Ravel", address="18 Ravenmere Drive", x=533,z=12194,w=34,d=30,h=115,
        decor={wall=0xd9ddd2,ceiling=0xe6e7df,crown=0xeef0ea,panel=0x2c5b5c,raised=0x36696a,base=0x173a3c,floor=0xb4b9b0,tile=0x8f9b96},
        rooms=10, podium=11, rows=32, first=29, tint=0x185155, trim=0xbce7db, face=0x638184, wood=0x805740,
        coat={wall=metal+0x3c6a6c,spandrel=M.glass+0x1f4c50,bars=0x7ba3a1,trim=metal+0x638184}},
    {name="Hotel Vesper", address="10 Pilot Avenue", x=283,z=12291,w=35,d=32,h=137,
        decor={wall=0xd2c9cb,ceiling=0xddd3d6,crown=0xe6dfe1,panel=0x46304a,raised=0x553b59,base=0x241728,floor=0x8e8288,tile=0x443a47},
        rooms=8, podium=4.12, rows=41, first=36, tint=0x38243c, trim=0xf5cc81, face=0x474351, wood=0x543529, serif=true, fascia=0.62,
        coat={wall=metal+0x3d3040,spandrel=metal+0x7d7080,bars=0x8d7246,trim=metal+0x51434f,sill=0.42}},
}

-- Six guest floors under the crown use the original tower's window spacing and setbacks.
for i,s in ipairs(Sites) do
    local scale = s.podium>5 and 0.87 or 1
    s.index,s.y,s.yaw = i,0,0
    s.width,s.depth = (s.w-0.24)*scale,(s.d-0.24)*scale
    s.pitch = (s.h-0.39-s.podium)/s.rows
    s.lift = -s.width/2+2.1
    s.heights = {[0]=0}
    s.order,s.names = {6,5,4,3,2,1,0},{[0]="G     Lobby"}
    s.rugs = {{x=-9.52,z=-8.49,w=5.91,d=5.3,top=0.0455},{x=9.52,z=-8.49,w=5.91,d=5.3,top=0.0455}}
    for n=1,6 do
        local number = s.first+n-1
        s.heights[n] = s.podium+(s.rows-7+n)*s.pitch
        s.names[n] = ("%d     Zimmer %d – %d"):format(number,number*100+1,number*100+s.rooms)
    end
end

function Sites.at(x,z)
    if z<12179 or z>12307 then return end
    for _,s in ipairs(Sites) do
        if math.abs(x-s.x)<=s.w/2 and math.abs(z-s.z)<=s.d/2 then return s end
    end
end

function Sites.cabin(p)
    local s = Sites.at(p.x,p.z)
    if s and math.abs(p.x-s.x-s.lift)<1.36 and math.abs(p.z-s.z)<1.29 then return s end
end

function Sites.guest(p)
    local n = p.state and p.state.floor
    if n and n>0 and not p.flight then
        local s = Sites.at(p.x,p.z)
        if s and s.heights[n] then return s,n end
    end
end

return Sites
