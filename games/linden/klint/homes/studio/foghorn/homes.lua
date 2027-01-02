local M = require("games.linden.scenery.materials")
local Keys = require("games.linden.klint.homes.studio.things.keys")
local Form = require("games.linden.klint.homes.studio.things.form")
local Rooms = require("games.linden.klint.homes.studio.things.rooms")
-- The flats below the roof. Four people live with their craft, the loft above them belongs to somebody with guests.
local Homes = {}
local walnut,oak,copper = 0x5d3c26,0xa57443,M.lacquer+0xa8613c
local black,paper = 0x23282a,0xeee7d4

local function seating(pen,x,z,rug,turned)
    pen:put(rug,x,z,turned and 90 or 0,0.002,1.2)
    pen:put("klint_wohn_couchtisch",x,z,0,0.01)
    if turned then
        pen:put("klint_wohn_leinensofa",x-1.9,z,90)
        pen:put("klint_wohn_sessel",x+1.7,z-0.6,-80)
    else
        pen:put("klint_wohn_leinensofa",x,z+1.7,180)
        pen:put("klint_wohn_sessel",x-0.8,z-1.5,10)
        pen:put("klint_wohn_sessel",x+0.8,z-1.5,-10)
    end
end

local function table_(pen,x,z,w,count)
    pen:block(x,z,w,0.95,0.76)
    local k = pen:at(x,0,z)
    k:bevel(0,0.735,0,w,0.05,1,walnut,0.02)
    for s=-1,1,2 do k:box(s*(w/2-0.2),0.36,0,0.08,0.72,0.8,black) end
    for i=1,count do for s=-1,1,2 do pen:put("restaurant_stuhl",x+(i-(count+1)/2)*w/count,z+s*0.85,s==1 and 180 or 0) end end
    pen:put("eigenheim_obstschale",x,z,0,0.76)
end

-- A canvas with a few broad fields of colour.
local function canvas(k,w,h,tones,seed)
    k:box(0,h/2,0,w,h,0.04,paper)
    for i=0,5 do
        local u,v = ((i*37+seed*11)%60)/100-0.3,((i*53+seed*17)%60)/100+0.2
        k:box(u*w,v*h,0.022,w*(0.2+(i*7+seed)%4*0.08),h*(0.1+(i*5+seed)%3*0.09),0.004+i*0.001,tones[(i+seed)%#tones+1])
    end
end

local function easel(pen,x,z,yaw,w,h,tones,seed)
    pen:block(x,z,0.8,0.6,1.6,yaw)
    local k = pen:at(x,0,z,yaw)
    for s=-1,1,2 do k:rod(s*0.36,0,0.16,s*0.1,2.1,-0.05,0.022,oak,5) end
    k:rod(0,0,-0.55,0,2,-0.05,0.022,oak,5)
    k:box(0,0.72,0.12,0.8,0.05,0.1,oak)
    canvas(k:at(0,0.75,0.11),w,h,tones,seed)
end

local sea = {0x35586a,0x7fa3a6,0xd9a25a,0x8c3e32,0x2b3b44,0xe3cfa2}

function Homes.painter(pen)
    seating(pen,-4.6,0.9,"klint_teppich_hafen")
    table_(pen,-0.4,-1.5,2.2,2)
    for i,p in ipairs({{3.2,1.6,150},{5.2,2,-160},{4.4,-1.2,70}}) do easel(pen,p[1],p[2],p[3],1+i*0.12,1.2-i*0.1,sea,i) end
    local k = pen:at(4.4,0,0.6)
    k:box(0,0.003,0,4.2,0.005,4.6,0xd6cdb6)
    for i=0,17 do k:box(((i*37)%40)/10-2,0.007,((i*53)%42)/10-2.1,0.08+i%3*0.06,0.003,0.07+i%4*0.04,sea[i%6+1]) end
    for i=0,3 do canvas(pen:wall("z1",-0.4+i*0.3,0.02,0.6,0.05+i*0.06),1.1,1.3-i*0.12,sea,i+4) end
    pen:put("klint_wohn_beistelltisch",3.9,0.4)
    for i=0,4 do pen:at(3.9,0.52,0.4):tube(math.sin(i)*0.14,0,math.cos(i)*0.14,math.sin(i)*0.14,0.11,math.cos(i)*0.14,0.035,0.035,8,sea[i+1]) end
    pen:put("zitrusbaum",-6.5,2.8)
    Rooms.pendant(pen,-4.6,0.9,2.5,0.4,copper,7)
    Rooms.pendant(pen,-0.4,-1.5,2.2,0.34,copper,6)
    Rooms.tube(pen,4.4,0.6,3.4,3.2,false,0x01fff6e6,8)
end

-- A paper backdrop rolls down from the ceiling and runs out over the floor.
function Homes.photographer(pen)
    seating(pen,3.9,0.6,"klint_teppich_flint")
    table_(pen,-0.6,-1.6,2.2,2)
    local k = pen:wall("x1",0.6,0,1.5,0.25)
    k:tube(-1.6,3.3,0,1.6,3.3,0,0.07,0.07,10,0x9da3a2)
    k:box(0,1.7,0.07,2.9,3.2,0.01,0xd9d5cb)
    k:box(0,0.006,1.5,2.9,0.012,2.9,0xd9d5cb)
    Form.slope(k,1.45,0.35,0.02,0.07,0.3,0.01,0xd9d5cb)
    pen:put("ton_kamera",-2.5,0.6,90)
    pen:put("ton_softbox",-3.4,2.6,-130)
    pen:put("ton_softbox",-3.5,-1.3,-50)
    pen:put("kneipe_barhocker",-5.4,0.6,90)
    Rooms.shelf(pen,"z1",-5.9,1.6,2.2,black,{0x23282a,0xd6d2c4,0x8c3e32})
    for i=0,3 do
        local p = pen:wall("z1",-2.3+i*0.95,1.3,0.4,0.01)
        p:box(0,0.5,0.015,0.72,1,0.03,black)
        p:box(0,0.5,0.032,0.6,0.86,0.004,paper)
        p:box(0,0.5+(i%2)*0.06,0.036,0.42,0.5,0.003,({0x4a5250,0x8f9a9b,0x2b3134,0x6f7a7c})[i+1])
    end
    pen:put("krankenhaus_gruenpflanze",6.5,2.8)
    Rooms.pendant(pen,3.9,0.6,2.5,0.4,black,7)
    Rooms.pendant(pen,-0.6,-1.6,2.2,0.3,black,6)
    Rooms.tube(pen,-3.6,0.6,3.5,2.6,true,0x01fff6e6,7)
end

function Homes.potter(pen)
    seating(pen,-4.6,0.9,"klint_teppich_rund")
    table_(pen,-0.4,-0.9,2.2,2)
    local clay = {0xb8714d,0xd9c3a0,0x59634a,0x8c5a3e,0x35586a,0xe6dcc6}
    local wheel = pen:at(3.1,0,0.9,180)
    pen:block(3.1,0.9,0.8,0.9,0.7)
    wheel:bevel(0,0.3,0,0.8,0.6,0.9,0x4a5250,0.06)
    wheel:tube(0,0.6,0.08,0,0.66,0.08,0.24,0.24,18,0xaeb3b0)
    wheel:tube(0,0.66,0.08,0,0.84,0.08,0.09,0.15,16,clay[1])
    pen:put("krankenhaus_hocker",3.1,0,0)
    local kiln = pen:at(6.2,0,-2.6)
    pen:block(6.2,-2.6,1,1,1.3)
    kiln:tube(0,0.25,0,0,1.15,0,0.46,0.46,10,0x9da3a2)
    kiln:tube(0,1.15,0,0,1.25,0,0.49,0.42,10,0x6f7a7c)
    for i=0,2 do kiln:tube(0,0.4+i*0.3,0,0,0.43+i*0.3,0,0.475,0.475,10,0x4a5250) end
    for r=0,3 do
        local s = pen:wall("z1",0.6,0.5+r*0.55,1.3,0.02)
        s:box(0,0,0.16,2.8,0.035,0.32,oak)
        for i=0,8 do
            local u,n = -1.24+i*0.31,i*3+r*5
            s:tube(u,0.02,0.16,u,0.1+n%4*0.04,0.16,0.045+n%3*0.02,0.07+n%4*0.012,12,clay[n%6+1])
            if n%4==1 then s:tube(u,0.14,0.16,u,0.28,0.16,0.07,0.025,12,clay[n%6+1]) end
        end
    end
    pen:block(0.6,-3.45,2.8,0.4,2.3)
    table_(pen,5.1,1.7,1.9,1)
    pen:put("zitrusbaum",-6.5,2.8)
    Rooms.pendant(pen,-4.6,0.9,2.5,0.4,0xd9c3a0,7)
    Rooms.pendant(pen,-0.4,-1.5,2.2,0.34,0xb8714d,6)
    Rooms.pendant(pen,4,0.9,2.7,0.4,0xb8714d,7)
end

function Homes.tailor(pen)
    seating(pen,3.9,0.6,"klint_teppich_hafen")
    table_(pen,-0.6,-1.6,2.2,2)
    pen:block(-4,0.9,2.6,1.3,0.9)
    local k = pen:at(-4,0,0.9)
    k:box(0,0.89,0,2.7,0.05,1.4,oak)
    for a=-1,1,2 do for b=-1,1,2 do k:box(a*1.2,0.43,b*0.55,0.08,0.86,0.08,walnut) end end
    k:box(-0.5,0.925,0.1,1.1,0.02,0.9,0x8c3e32)
    k:box(0.7,0.95,-0.2,0.4,0.07,0.7,0x35586a)
    pen:put("zweitfaden_naehmaschine",-1.7,2.7,180)
    for i=0,1 do pen:put(i==0 and "corvane_figur_robe" or "corvane_figur_herren",-6.2+i*1.3,2.9,160-i*20) end
    local rolls = {0x8c3e32,0x35586a,0xd9a25a,0x59634a,0xe3cfa2,0x6d4a6a,0x23282a}
    for r=0,2 do
        local s = pen:wall("x1",-1.4,0.5+r*0.7,1.2,0.02)
        s:box(0,0,0.2,2.5,0.035,0.4,oak)
        for i=0,11 do s:tube(-1.1+i*0.2,0.1,0.02,-1.1+i*0.2,0.1,0.38,0.085,0.085,10,M.wool+rolls[(i+r*3)%7+1]) end
    end
    pen:block(-pen.hw+0.45,-1.4,0.4,2.5,2)
    pen:put("krankenhaus_gruenpflanze",6.5,2.8)
    Rooms.pendant(pen,3.9,0.6,2.5,0.4,0xe3cfa2,7)
    Rooms.pendant(pen,-0.6,-1.6,2.2,0.3,0xe3cfa2,6)
    Rooms.tube(pen,-4,0.9,2.5,2.4,false,0x01fff2dc,7)
end

-- The long kitchen stands at the rear wall, its island faces the windows.
function Homes.kitchen(pen)
    pen:lean("eigenheim_wandkueche","z1",-0.9,0,0.02)
    pen:put("eigenheim_kochinsel",-0.9,0.7,180)
    Rooms.pendant(pen,-0.9,0.7,2.2,0.26,copper,6)
end

function Homes.galley(pen)
    pen:lean("eigenheim_wandkueche","x2",0,0,0.02)
    Rooms.pendant(pen,0,0,2.5,0.26,copper,6)
end

-- A large sitting room with a stove, a grand piano and the city on two sides.
function Homes.loft(pen)
    pen:put("klint_teppich_crown",0.2,-0.7,90,0.002,1.5)
    pen:put("klint_wohn_couchtisch",0.2,-0.7,0,0.01)
    pen:put("klint_wohn_leinensofa",-1.7,-0.7,90)
    pen:put("klint_wohn_leinensofa",0.2,-2.6,0)
    for s=-1,1,2 do pen:put("klint_wohn_sessel",1.9,-0.7+s*0.6,-90+s*10) end
    Keys.grand(pen,1.6,2.7,-60)
    local k = pen:wall("x2",-3.1,0,0.6,0.1)
    k:bevel(0,0.55,0.3,0.9,0.9,0.5,black,0.04)
    k:box(0,0.6,0.56,0.62,0.5,0.01,0x01ff9a4a)
    k:tube(0,1,0.3,0,pen.clear,0.3,0.1,0.1,12,black)
    pen:block(3.4,-3.1,0.6,0.95,1.2)
    Rooms.shelf(pen,"z1",-1.6,3,2.8,walnut,{0x8c3e32,0x35586a,0xd9a25a,0xe6dcc6,0x59634a,0x23282a})
    pen:put("moewenhof_stehlampe",-3,-2.5)
    pen:put("zitrusbaum",3.2,4)
    Rooms.pendant(pen,0.2,-0.7,2.9,0.55,copper,9)
    Rooms.pendant(pen,1.4,2.7,3,0.3,copper,7)
end

function Homes.dining(pen)
    table_(pen,-1,0.05,3.2,3)
    for i=-1,1 do Rooms.pendant(pen,-1+i*1.1,0.05,2.1,0.24,copper,i==0 and 8 or 4) end
    pen:lean("eigenheim_konsole","z1",2.9,0,0.02)
end

function Homes.island(pen)
    pen:lean("eigenheim_wandkueche","z1",-0.2,0,0.02)
    pen:put("eigenheim_kochinsel",-0.2,0.1,180)
    for i=-1,1 do pen:put("kneipe_barhocker",-0.2+i*0.85,0.86,180) end
    pen:put("polizei_kaffeeautomat",-1.1,0.1,0,0.92)
    for i=-1,1,2 do Rooms.pendant(pen,-0.2+i*0.8,0.1,2.2,0.24,copper,6) end
    pen:put("krankenhaus_gruenpflanze",3.5,1.4)
end

function Homes.gallery(pen)
    for i=0,2 do canvas(pen:wall("x2",-4+i*4.6,1.2,0.5,0.02),0.9,1.2,sea,i+9) end
    for i=-1,1 do Rooms.pendant(pen,0,i*3.4,2.9,0.2,copper,5) end
    pen:put("klint_teppich_hotel",0,2.6,90,0.002,0.9)
    pen:put("klint_teppich_hotel",0,-1.6,90,0.002,0.9)
end

function Homes.study(pen)
    pen:lean("eigenheim_schreibtisch","x2",-0.2,0,0.02)
    pen:put("polizei_drehstuhl",2.9,-0.2,90)
    Rooms.shelf(pen,"z2",-1,5,2.8,walnut,{0x8c3e32,0x35586a,0xd9a25a,0xe6dcc6,0x59634a})
    pen:put("klint_wohn_sessel",-1.2,-1.2,20)
    pen:put("moewenhof_stehlampe",-2.1,-1.9)
    pen:put("klint_teppich_rund",-0.6,-0.6,0,0.002)
    pen:put("ton_gitarre",0.8,-2.1,10)
    Rooms.pendant(pen,0.4,0,2.8,0.36,copper,7)
end

function Homes.bedroom(pen)
    pen:lean("eigenheim_polsterbett","x2",-0.3,0,0.02)
    for s=-1,1,2 do
        pen:put("klint_wohn_beistelltisch",3.3,-0.3+s*1.45)
        pen:put("klint_wohn_tischlampe",3.3,-0.3+s*1.45,0,0.52)
    end
    pen:put("klint_teppich_flint",1.3,-0.3,90,0.002,1.1)
    pen:lean("eigenheim_ankleide","z2",-1.8,0,0.02)
    pen:put("klint_wohn_sessel",-2.9,-1.9,40)
    pen:put("zitrusbaum",-1.5,-2)
    Rooms.pendant(pen,0,-0.3,2.9,0.45,0xe6dcc6,7)
end

-- The roof garden: a lounge under a sail at the corner, loungers and a telescope along the quiet side.
function Homes.roof(pen)
    local z = 5.6
    pen:at(0,0,z):box(0,0.012,0,3.7,0.024,5.4,M.planks+0x8a6a4a)
    pen:put("klint_wohn_leinensofa",-1.2,z,90,0.024)
    pen:put("eigenheim_lattentisch",0.45,z,90,0.024)
    for s=-1,1,2 do pen:put("eigenheim_terrassensessel",0.45,z+s*1.9,s==1 and 180 or 0,0.024) end
    pen:put("kneipe_windlicht",0.45,z+0.3,0,0.444)
    pen:put("zitrusbaum",-1.3,8.3)
    pen:put("story_fernrohr",1,8.2,0)
    for i=0,2 do
        pen:put("suedkap_sonnenliege",-0.9,1-i*1.7,90)
        pen:put("pflanzkuebel",1.5,0.2-i*2.4)
    end
    for i=0,3 do
        local k = pen:at(-1.5,0,-4.8-i*1.1)
        k:bevel(0,0.3,0,0.7,0.6,0.95,walnut,0.02)
        for j=-1,1 do k:ball(0,0.8+(i+j)%2*0.08,j*0.28,0.3,M.leaves+((i+j)%2==0 and 0x4b6a3c or 0x6d8a4f),0.36) end
        pen:block(-1.5,-4.8-i*1.1,0.7,0.95,0.9)
    end
    for i=0,3 do pen:put("eigenheim_wegleuchte",1.75,7.4-i*4.4) pen:light(1.6,0.8,7.4-i*4.4,4) end
end

-- Between the doors of the loft and the edge towards the park stand long boxes with grasses.
function Homes.front(pen)
    for i=0,5 do
        local x = -11+i*4.35
        local k = pen:at(x,0,pen.hd-0.6)
        k:bevel(0,0.28,0,2.3,0.56,0.6,M.iron+0x4a5250,0.03)
        for j=-3,3 do
            k:ball(j*0.32,0.66+(j+i)%2*0.06,0,0.24,M.leaves+((i+j)%3==0 and 0x7b8a52 or 0x4f6b41),0.34)
            k:rod(j*0.32,0.6,0,j*0.36,1.25,0.06,0.006,0xb9a47c,3)
        end
        pen:block(x,pen.hd-0.6,2.3,0.6,0.9)
        if i%2==0 then pen:put("eigenheim_wegleuchte",x+2.15,pen.hd-0.6) pen:light(x+2.15,0.8,pen.hd-0.8,5) end
    end
    pen:put("bistrotisch",6.3,-0.3)
    for s=-1,1,2 do pen:put("eigenheim_flechtstuhl",6.3+s*0.86,-0.3,-90*s) end
    pen:put("kneipe_windlicht",6.3,-0.3,0,0.78)
end

return Homes
