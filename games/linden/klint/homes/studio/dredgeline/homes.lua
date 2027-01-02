local M = require("games.linden.scenery.materials")
local Keys = require("games.linden.klint.homes.studio.things.keys")
local Rooms = require("games.linden.klint.homes.studio.things.rooms")
local Urban = require("games.linden.klint.homes.studio.things.urban")
-- The flats under the roof: a muralist, a metal sculptor, a sneaker maker and a dancer, above them the loft.
local Homes = {}
local coral,foam,sand,ink = 0xe06a4e,0x7cc2b4,0xe9d9b6,0x22313a
local black,steel,ply = 0x1f2427,0x8f9695,M.planks+0xa98e6c
local shade = M.lacquer+0x2b3337

-- A corner to sit in and a table for four. Both keep to their own side of the room.
local function corner(pen,x,rug)
    pen:put(rug,x,1.2,0,0.002,1.2)
    pen:put("lichtflut_sofa",x,2.8,180)
    pen:put("friseur_couchtisch",x,1.15)
    pen:put("motel_sessel",x,-0.5,0)
    Rooms.pendant(pen,x,1.2,2.5,0.36,shade,7)
end

local function table_(pen,x,z)
    pen:put("restaurant_rundtisch",x,z)
    for i=0,3 do
        local a = i*math.pi/2+math.pi/4
        pen:put("restaurant_stuhl",x+1.05*math.sin(a),z+1.05*math.cos(a),math.deg(a)+180)
    end
    Rooms.pendant(pen,x,z,2.3,0.3,M.lacquer+foam,6)
end

-- Spray cans in a row, every lid in its own colour.
local function cans(k,count,w,seed)
    local tones = {coral,foam,sand,ink,0xd9a441,0x8f6fae}
    for i=0,count-1 do
        local u,tone = -w/2+(i+0.5)*w/count,tones[(i*5+seed)%6+1]
        k:tube(u,0,0,u,0.17,0,0.032,0.032,8,0xd9dbd5)
        k:tube(u,0.05,0,u,0.13,0,0.033,0.033,8,tone)
        k:tube(u,0.17,0,u,0.215,0,0.027,0.025,8,tone)
    end
end

function Homes.muralist(pen)
    corner(pen,-5,"lichtflut_teppich")
    table_(pen,-1.2,0.4)
    for i=0,1 do
        local x = 3.1+i*2.3
        local k = pen:at(x,0,2.9,180)
        pen:block(x,2.9,2,0.5,2.1)
        k:box(0,1.25,0.06,2,2,0.05,0xe9e9e2)
        for s=-1,1,2 do k:rod(s*0.7,0,0.25,s*0.7,2.3,-0.05,0.025,0x8a7154,5) end
        for j=0,5 do
            local u,y = ((j*37+i*13)%120)/100-0.6,0.55+((j*53+i*29)%130)/100
            k:tube(u,y,0.088+j*0.001,u,y,0.089+j*0.001,0.34-j*0.04,0.34-j*0.04,20,({coral,foam,ink,sand,0xd9a441,0x8f6fae})[(j+i*2)%6+1])
        end
    end
    for r=0,2 do
        local s = pen:wall("z1",4.9,0.7+r*0.42,1.5,0.02)
        s:box(0,0,0.1,2.9,0.03,0.2,ply)
        cans(pen:wall("z1",4.9,0.716+r*0.42,1.5,0.12),20,2.8,r)
    end
    pen:at(4.2,0,0.6):box(0,0.003,0,4,0.005,3.4,0xcfd2cb)
    for i=0,13 do pen:at(2.6+(i*37%33)/10,0.006,-0.9+(i*53%29)/10):box(0,0,0,0.1+i%3*0.07,0.003,0.08+i%4*0.05,({coral,foam,ink,sand})[i%4+1]) end
    pen:put("krankenhaus_hocker",4.2,1.4)
    Rooms.tube(pen,4.2,0.6,3.2,3.4,false,0x01f6f8f2,8)
end

function Homes.welder(pen)
    corner(pen,4.1,"motel_teppich")
    table_(pen,0.8,0.3)
    pen:put("ganghof_werkbank",-5,-3,0)
    pen:put("ganghof_werkbank",-5.9,0.4,90)
    local function figure(x,z,seed)
        pen:block(x,z,0.9,0.9,1.9)
        local k = pen:at(x,0,z)
        k:bevel(0,0.12,0,0.9,0.24,0.9,M.concrete+0x8f9290,0.02)
        local u,y,v = 0,0.24,0
        for i=1,7 do
            local a,b = u+math.sin(i*1.9+seed)*0.28,v+math.cos(i*2.3+seed)*0.22
            k:rod(u,y,v,a,y+0.24,b,0.045,i%3==0 and M.lacquer+coral or M.iron+0x6a5f55,6)
            u,y,v = a*0.7,y+0.24,b*0.7
        end
        k:loop(0,1.45,0,0.38,0.38,0.03,M.iron+0x6a5f55,false,18)
    end
    figure(-3.1,1.7,1)
    figure(-1.9,2.6,4)
    for i=0,1 do
        local x = -6.1+i*0.42
        pen:at(x,0,2.9):tube(0,0,0,0,1.3,0,0.14,0.14,12,i==0 and M.lacquer+foam or M.lacquer+coral)
        pen:at(x,0,2.9):tube(0,1.3,0,0,1.48,0,0.13,0.04,12,steel)
    end
    pen:block(-5.9,2.9,0.8,0.36,1.5)
    Rooms.tube(pen,-4.4,0,3.2,3,true,0x01f6f8f2,8)
end

function Homes.sneakers(pen)
    corner(pen,-5,"motel_teppich")
    table_(pen,-1.2,0.4)
    Urban.sneakers(pen,"z1",5,0.5,8,6)
    pen:block(5,-3.5,2.8,0.4,2.4)
    pen:put("zweitfaden_tisch",4.2,0.6)
    pen:put("zweitfaden_naehmaschine",5.6,2.9,180)
    pen:put("krankenhaus_hocker",4.2,-0.5,0)
    local k = pen:at(2.1,0,2.6)
    pen:block(2.1,2.6,0.6,0.6,1.1)
    k:bevel(0,0.45,0,0.6,0.9,0.6,ply,0.02)
    for s=-1,1,2 do k:bevel(s*0.1,0.97,0,0.1,0.1,0.28,s==1 and coral or foam,0.03) end
    Rooms.tube(pen,4.2,0.4,3.2,3,false,0x01f6f8f2,8)
end

-- A mirror wall, a bar to hold on to and a free floor.
function Homes.dancer(pen)
    corner(pen,4.1,"lichtflut_teppich")
    table_(pen,0.8,0.3)
    local k = pen:wall("x1",0,0.1,3,0.01)
    for i=-1,1 do k:box(i*1.9,1.15,0.015,1.86,2.3,0.02,M.lacquer+0x9fb0b2) end
    k:rod(-2.8,1,0.24,2.8,1,0.24,0.025,0xa98e6c,8)
    for i=-1,1 do k:rod(i*2.5,1,0,i*2.5,1,0.24,0.016,steel,6) end
    pen:at(-4.4,0,0.4):box(0,0.006,0,3.8,0.01,5.4,0x2f3b42)
    pen:put("moewenhof_plattenspieler",-2.2,3.1,180,0.5)
    pen:at(-2.2,0,3.1):bevel(0,0.25,0,0.6,0.5,0.45,ply,0.02)
    pen:block(-2.2,3.1,0.6,0.45,0.5)
    Rooms.tube(pen,-4.4,0.4,3.2,4,true,0x01f6f8f2,8)
end

-- The row stands at the outer wall, wherever that is.
function Homes.kitchen(pen)
    local side = pen.x<0 and "x1" or "x2"
    pen:lean("eigenheim_wandkueche",side,0,0,0.02,0.94)
    Rooms.pendant(pen,0,0,2.5,0.26,M.lacquer+foam,6)
end

-- Sofas around a low table, decks at the window and a coral grand.
function Homes.loft(pen)
    pen:put("lichtflut_teppich",-1.6,0.6,0,0.002,1.9)
    pen:put("lichtflut_sofa",-1.6,2.6,180)
    pen:put("lichtflut_sofa",-4,0.6,90)
    pen:put("friseur_couchtisch",-1.6,0.8)
    for s=-1,1,2 do pen:put("motel_sessel",-1.6+s*0.8,-1.1,s*-8) end
    Keys.grand(pen,3.3,1.2,-120,M.lacquer+coral)
    Urban.decks(pen,0.2,-2.2,180)
    Rooms.shelf(pen,"z1",-3.4,3.8,2.9,black,{coral,foam,sand,ink,0xe9e9e2,0xd9a441})
    pen:put("pflanzkuebel",5,3.1)
    pen:put("moewenhof_stehlampe",-5,2.9)
    Rooms.pendant(pen,-1.6,0.6,2.7,0.6,M.lacquer+coral,9)
    Rooms.pendant(pen,3.1,1,2.9,0.3,shade,7)
end

function Homes.island(pen)
    pen:lean("eigenheim_wandkueche","z1",-1.1,0,0.02)
    pen:put("eigenheim_kochinsel",-1.1,-0.9,180)
    for i=-1,1 do pen:put("saltlight_barhocker",-1.1+i*0.85,-0.1,180) end
    pen:put("polizei_kaffeeautomat",-2,-0.9,0,0.92)
    for i=-1,1,2 do Rooms.pendant(pen,-1.1+i*0.8,-0.9,2.2,0.24,shade,6) end
    pen:put("restaurant_rundtisch",1.6,2)
    for i=0,3 do
        local a = i*math.pi/2+math.pi/4
        pen:put("restaurant_stuhl",1.6+1.05*math.sin(a),2+1.05*math.cos(a),math.deg(a)+180)
    end
    Rooms.pendant(pen,1.6,2,2.4,0.36,M.lacquer+foam,7)
end

function Homes.passage(pen)
    Urban.mural(pen,"x1",1.6,0.2,3,3.4,{ink,foam,coral,sand},11)
    pen:put("motel_kuebel",1.5,-2.9)
    Rooms.pendant(pen,0,0,2.9,0.3,shade,6)
end

function Homes.gallery(pen)
    for i=-1,1 do Rooms.tube(pen,i*4.4,0,3.4,2.4,false,0x01ffe6c4,6) end
    Urban.strip(pen,"z2",-7.3,7.3,0.25,0xffd9a8)
end

function Homes.study(pen)
    pen:lean("eigenheim_schreibtisch","x1",-0.6,0,0.02)
    pen:put("polizei_drehstuhl",-1.35,-0.6,-90)
    Keys.stack(pen,0.4,-2.4,0,3,5)
    pen:put("krankenhaus_hocker",0.4,-1.6,180)
    pen:put("motel_sessel",1.9,-1.2,-60)
    Rooms.shelf(pen,"x2",1.2,2.4,2.8,black,{coral,sand,ink,0xe9e9e2,foam})
    pen:put("motel_teppich",0,-0.4,0,0.002,0.9)
    Rooms.pendant(pen,0,0,2.7,0.36,M.lacquer+coral,7)
end

function Homes.bedroom(pen)
    pen:lean("eigenheim_polsterbett","z1",0.6,0,0.02)
    for s=-1,1,2 do
        pen:put("motel_beistelltisch",0.6+s*1.45,-2.5)
        pen:put("klint_wohn_tischlampe",0.6+s*1.45,-2.5,0,0.5)
    end
    pen:put("lichtflut_teppich",0.6,-0.5,0,0.002,1.3)
    pen:lean("eigenheim_ankleide","x1",0.3,0,0.02)
    pen:put("motel_sessel",3.6,1.7,-130)
    Rooms.pendant(pen,0.6,0,2.8,0.45,shade,7)
end

-- A square deck: a fire bowl between long benches, loungers towards the harbour and a bar under a steel frame.
function Homes.roof(pen)
    pen:at(0,0,-5.4):box(0,0.012,0,7.4,0.024,8.6,ply)
    local f = pen:at(-0.4,0,1.6)
    pen:block(-0.4,1.6,1.1,1.1,0.5)
    f:tube(0,0,0,0,0.42,0,0.5,0.62,18,M.concrete+0x7d8282)
    f:tube(0,0.42,0,0,0.44,0,0.5,0.5,18,0x01ff9a4a)
    for i=0,4 do f:rod(math.sin(i)*0.28,0.44,math.cos(i)*0.28,0,0.7,0,0.035,0x3b2f28,5) end
    pen:light(-0.4,1,1.6,6)
    for s=-1,1,2 do pen:put("fanlounge_rattansessel",-0.4+s*1.7,1.6,-s*90) end
    pen:put("fanlounge_rattansessel",-0.4,3.3,180)
    for i=0,2 do pen:put("suedkap_sonnenliege",-2.5,-2.4-i*1.8,90) end
    local b = pen:at(1.2,0,-7.6)
    for a=-1,1,2 do for c=-1,1,2 do b:box(a*1.9,1.3,c*1.1,0.1,2.6,0.1,M.iron+0x2a3034) pen:block(1.2+a*1.9,-7.6+c*1.1,0.1,0.1,2.6) end end
    for i=0,8 do b:box(-1.9+i*0.475,2.63,0,0.05,0.1,2.5,ply) end
    for c=-1,1,2 do b:box(0,2.56,c*1.1,3.9,0.12,0.1,M.iron+0x2a3034) end
    b:bevel(0,0.5,0,2.6,1,0.6,M.concrete+0x8f9290,0.02)
    b:bevel(0,1.03,0,2.8,0.06,0.8,ply,0.02)
    pen:block(1.2,-7.6,2.8,0.7,1.06)
    for i=-1,1 do pen:put("saltlight_barhocker",1.2+i*0.85,-6.75,180) end
    pen:light(1.2,2.3,-7,6)
    for i=0,4 do
        local z = -8.9+i*4.3
        if i~=0 then
            local k = pen:at(-3.35,0,z)
            k:bevel(0,0.3,0,0.7,0.6,1.9,M.iron+0x4a5459,0.02)
            for j=-2,2 do
                k:ball(0,0.75+(i+j)%2*0.06,j*0.36,0.3,M.leaves+((i+j)%2==0 and 0x4f6b41 or 0x7b8a52),0.4)
                k:rod(0,0.6,j*0.36,0.1,1.35,j*0.4,0.007,0xb9a47c,3)
            end
            pen:block(-3.35,z,0.7,1.9,0.9)
        end
    end
    pen:put("bistrotisch",1.9,8.1)
    for s=-1,1,2 do pen:put("eigenheim_flechtstuhl",1.9+s*0.86,8.1,-90*s) end
    pen:put("story_fernrohr",-1.4,8.9,0)
    for i=0,3 do pen:put("eigenheim_wegleuchte",3.6,9.2-i*5) pen:light(3.4,0.8,9.2-i*5,4) end
end

return Homes
