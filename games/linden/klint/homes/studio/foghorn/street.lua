local M = require("games.linden.scenery.materials")
local Desks = require("games.linden.klint.homes.studio.things.desks")
local Rooms = require("games.linden.klint.homes.studio.things.rooms")
-- The ground floor: hall, lifts, loading room and the shops nobody has rented yet.
local Street = {}
local copper,walnut,stone = M.lacquer+0xa8613c,M.planks+0x5d3c26,M.concrete+0xd2c19f

-- Inlaid bands of darker stone and a copper ring lead from the door to the lifts.
local function floor(pen)
    local k = pen:at(0,0,0)
    for s=-1,1,2 do
        k:box(s*(pen.hw-0.7),0.002,0,0.14,0.004,2*pen.hd-1.4,0x6b4a35)
        k:box(0,0.002,s*(pen.hd-0.7),2*pen.hw-1.26,0.004,0.14,0x6b4a35)
    end
    k:loop(0,0.004,0,1.9,1.9,0.022,0xa8613c,false,28)
    k:loop(0,0.004,0,1.6,1.6,0.012,0x6b4a35,false,28)
end

function Street.hall(pen)
    floor(pen)
    Rooms.desk(pen,-4.6,-1.2,90,4.2,walnut,copper)
    pen:lean("motel_schluesselbrett","x1",-1.2,1.5)
    Rooms.mailboxes(pen,"x2",-2.2,9,6,copper)
    pen:put("eigenheim_paketstele",pen.hw-0.6,1,-90)
    pen:put("klint_teppich_crown",4.55,3,90)
    pen:put("klint_wohn_couchtisch",4.55,3,0,0.01)
    pen:put("klint_wohn_leinensofa",6.45,3,-90)
    for s=-1,1,2 do pen:put("klint_wohn_sessel",4.45,3+s*1.75,s==1 and 180 or 0) end
    pen:put("krankenhaus_zeitschrift",3.5,3.1,30,0.49)
    for _,p in ipairs({{-6.2,4.5},{6.3,4.85},{-6.2,-4.5},{6.2,-4.6}}) do pen:put("krankenhaus_gruenpflanze",p[1],p[2]) end
    pen:lean("klint_bild_horizont","x1",2.4,1.3,nil,0.85)
    local k = pen:at(0,0,0)
    for _,x in ipairs({-3.4,3.4}) do for _,z in ipairs({-2.2,2.6}) do
        k:bevel(x,pen.clear/2,z,0.62,pen.clear,0.62,stone,0.08)
        k:bevel(x,0.14,z,0.78,0.28,0.78,0x6b4a35,0.04)
        k:bevel(x,pen.clear-0.16,z,0.86,0.3,0.86,copper,0.06)
        pen:block(x,z,0.62,0.62,2.6)
    end end
    for _,x in ipairs({-4.9,0,4.9}) do for _,z in ipairs({-2.9,2.2}) do Rooms.pendant(pen,x,z,3,0.34,copper,7) end end
end

function Street.lifts(pen)
    Rooms.tube(pen,-5,0.3,3.5,2.6,false,nil,6)
    Rooms.tube(pen,3.4,0.3,3.5,2.6,false,nil,6)
    pen:put("motel_kuebel",-1.75,-0.75)
end

function Street.vacant(pen,space) Rooms.vacant(pen,space.seed) end

-- Flight cases on their way up, a hand truck and the roller gate to the yard.
function Street.loading(pen)
    local k = pen:wall("z1",0,0,1.5)
    for i=0,11 do k:box(0,0.12+i*0.24,0.05,3.2,0.22,0.05,i%2==0 and 0x6f7a7c or 0x7b8688) end
    for s=-1,1,2 do k:box(s*1.68,1.45,0.08,0.14,2.9,0.16,0x2a2f31) end
    k:box(0,2.98,0.12,3.5,0.3,0.26,0x2a2f31)
    for i,p in ipairs({{-2.6,-2.6,0},{-2.6,-1.3,8},{2.5,-2.7,0},{2.5,-1.4,-6}}) do pen:put("speicher_case",p[1],p[2],p[3]) if i%2==1 then pen:put("speicher_case",p[1],p[2],p[3]+4,0.79) end end
    Desks.rack(pen,2.7,1,-90,11,3)
    pen:put("baudi_haus_hubwagen",-2.4,1.5,90)
    Rooms.tube(pen,0,0,3.4,3.4,false,nil,8)
end

return Street
