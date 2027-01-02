local M = require("games.linden.scenery.materials")
local Desks = require("games.linden.klint.homes.studio.things.desks")
local Form = require("games.linden.klint.homes.studio.things.form")
local Keys = require("games.linden.klint.homes.studio.things.keys")
local Rooms = require("games.linden.klint.homes.studio.things.rooms")
local Sound = require("games.linden.klint.homes.studio.things.sound")
-- The storey of the live room: recording hall, control room, booths, lounge and pantry.
local Record = {}
local walnut,oak,copper = 0x5d3c26,0xa57443,M.lacquer+0xa8613c
local ochre,ox,moss,sand = M.wool+0xb98443,M.wool+0x7b3429,M.wool+0x59634a,M.wool+0xc9b48c
local brown,black = 0x4a3020,0x23282a

-- Trusses of old timber carry the lamps and the clouds high above the floor.
local function trusses(pen)
    for i=-2,2 do
        local k = pen:at(0,6.4,i*4.1)
        k:box(0,0,0,2*pen.hw-0.3,0.3,0.24,walnut)
        k:box(0,1.9,0,2*pen.hw-0.3,0.22,0.22,walnut)
        for s=-1,1,2 do
            k:rod(s*(pen.hw-0.3),0.1,0,s*0.1,1.85,0,0.09,walnut,4)
            k:rod(s*2.4,0.1,0,s*2.4,1.85,0,0.07,walnut,4)
            k:box(s*2.4,0,0,0.3,0.36,0.28,0x2f3638)
        end
    end
end

-- Chairs and music stands for the strings in two bows before the conductor.
local function strings(pen,x,z)
    for row=0,1 do
        for i=0,2+row do
            local a = math.rad(-48+96*i/(2+row))
            local r = 1.75+row*1.25
            local u,v = x+r*math.sin(a),z-r*math.cos(a)
            pen:put("bugholzstuhl",u,v,-math.deg(a))
            Sound.stand(pen,u-0.72*math.sin(a),v+0.72*math.cos(a),180-math.deg(a),true)
        end
    end
    Sound.stand(pen,x,z+0.35,0,true)
    Sound.boom(pen,x+0.9,z-0.5,-160,1.2,2.5)
end

function Record.live(pen)
    trusses(pen)
    Sound.slats(pen,"x1",-9.6,-3.4,0.3,3.6,oak)
    Sound.diffuser(pen,"x1",-1.4,0.4,3.2,3,oak)
    Sound.slats(pen,"x1",0.8,6.2,0.3,3.6,oak)
    Sound.panels(pen,"x1",6.6,9.8,0.4,3.6,{ochre,ox},walnut)
    for s=0,1 do Sound.panels(pen,"x1",-9.6+s*9.8,-0.4+s*10,4.2,5.9,{sand,ochre,ox},walnut) end
    Sound.panels(pen,"x2",-1.1,0.4,0.4,3.4,{ox},walnut)
    Sound.panels(pen,"x2",2.3,4.4,0.4,3.4,{ochre,ox},walnut)
    Sound.skyline(pen,"x2",6.6,3.5,4.4,1.9,oak)
    Sound.slats(pen,"x2",-6.4,2.4,4.2,5.9,oak)
    for i=0,15 do
        local k = pen:wall("z2",-4.2+i*0.56,0.05,0.28,0.05)
        k:tube(0,0,0.06,0,5.6,0.06,0.16,0.12,7,i%2==0 and M.velvet+0x74291f or M.velvet+0x69231b)
    end
    pen:wall("z2",0,5.65,4.2,0.05):box(0,0,0.08,8.7,0.06,0.06,copper)
    for s=-1,1,2 do Sound.trap(pen,s,1,0.9,ox,6) end
    Sound.pane(pen,"x2",6.6,0.9,3.6,1.7,walnut)
    Sound.pane(pen,"x2",-8.59,1,1.7,1.4,walnut)
    Sound.pane(pen,"z1",-0.81,1,1.9,1.4,walnut)
    Sound.signal(pen,"x2",1.31)
    Sound.signal(pen,"z1",3.19)
    Sound.sockets(pen,"x2",3.4,0.3)
    Sound.sockets(pen,"x1",-2.9,0.3)
    Sound.hooks(pen,"x2",-4.1,1.9,1)

    pen:put("klint_teppich_crown",-1.1,6,0,0.002,1.25)
    Keys.grand(pen,-1.3,5.6,-35)
    Sound.boom(pen,0.9,7.5,-130,1.4,1.5)
    Sound.boom(pen,-3.4,4.3,60,1.1,1.5)
    pen:put("klint_teppich_hafen",-0.2,0.2,90,0.002,1.4)
    strings(pen,-0.3,1.6)
    pen:put("speicher_teppich",-1.9,-6.6,0,0.002)
    pen:put("ton_drums",-1.9,-6.9,180)
    pen:put("krankenhaus_hocker",-1.9,-7.9,0)
    for _,p in ipairs({{-3.3,-5.4,150},{-0.5,-5.4,-150},{-1.9,-4.9,180}}) do Sound.boom(pen,p[1],p[2],p[3],1,1.5) end
    Sound.gobo(pen,-3.75,-4,12,1.7,1.5,ochre)
    Sound.gobo(pen,0.6,-5.9,82,1.7,1.5,ox)
    pen:put("klint_teppich_rund",2.5,-4.5,0,0.002,0.8)
    pen:put("ton_amp",3.7,-5.1,-60)
    pen:put("ton_amp",3.9,-4,-95)
    pen:put("ton_gitarre",2.9,-5.9,-30)
    pen:put("ton_gitarre",1.9,-6.1,-10)
    pen:put("ton_mikro",2.2,-3.3,0)
    Keys.upright(pen,-3.7,-1.2,90,walnut)
    Keys.stack(pen,3.5,9.3,180,2,1)
    pen:put("krankenhaus_hocker",3.5,8.5,0)
    for _,p in ipairs({{-4.1,8.9},{3.9,-7.2}}) do pen:put("moewenhof_stehlampe",p[1],p[2]) end
    Sound.cable(pen,black,{4.4,3.4,3.1,3.1,2.4,4.6,1,6.2,0.9,7.5})
    Sound.cable(pen,0x7b3429,{4.4,3.5,2.6,2.3,1.9,0.9,0.7,1})
    Sound.cable(pen,black,{-4.5,-2.9,-3.2,-3.1,-2.9,-4.6,-1.9,-4.9})
    Sound.cable(pen,0x35586a,{3.7,-4.9,3,-3.9,2.2,-3.3})
    Sound.coil(pen,1.5,8.9,black)
    Sound.coil(pen,-3.9,2.4,0x7b3429)

    for i=-1,1 do Sound.cloud(pen,0,i*6.1,5.6,3,5.4,i==0 and sand or ochre,0,0.16) end
    for i=-2,2 do for s=-1,1,2 do Rooms.pendant(pen,s*2.4,i*4.1,4.35,0.3,copper,i%2==0 and 9 or 7) end end
end

-- The console looks through the wide window into the hall. Wide loudspeakers sit in the wall on both sides.
function Record.control(pen)
    local middle = 0.01
    Sound.pane(pen,"x1",middle,0.9,3.6,1.7,walnut)
    for s=-1,1,2 do
        local k = pen:wall("x1",middle+s*2.75,0,0.5,0.02)
        k:bevel(0,1.9,0.16,1.3,3.8,0.34,0x4a5250,0.1)
        k:bevel(0,2.45,0.34,0.94,1.3,0.06,brown,0.02)
        for i,r in ipairs({0.2,0.2,0.09}) do
            k:tube(0,2.05+(i-1)*0.42,0.36,0,2.05+(i-1)*0.42,0.385,r,r*0.92,14,i==3 and 0xd8b45a or 0xcfc6b0)
            k:tube(0,2.05+(i-1)*0.42,0.384,0,2.05+(i-1)*0.42,0.395,r*0.35,r*0.2,10,black)
        end
    end
    Desks.console(pen,-1.55,middle,90,4,walnut,true)
    pen:put("polizei_drehstuhl",-0.35,middle-0.5,-90)
    pen:put("polizei_drehstuhl",-0.35,middle+0.8,-100)
    for s=-1,1,2 do Desks.monitor(pen,-2.75,middle+s*1.5,90-s*-24,1.27) end
    pen:at(-2.75,0,middle):box(0,1.24,0,0.3,0.04,3.6,walnut)
    Desks.rack(pen,0.9,-2.7,0,10,1)
    Desks.rack(pen,1.6,-2.7,0,10,4)
    Desks.tape(pen,-1.6,3.05,180)
    Desks.tape(pen,-0.6,3.05,180)
    pen:put("klint_teppich_crown",1.9,0.5,90,0.002)
    pen:put("klint_wohn_leinensofa",3.1,0.5,-90)
    pen:put("klint_wohn_couchtisch",1.45,0.5)
    pen:put("klint_wohn_tischlampe",3,2.55,0,0.55)
    pen:put("klint_wohn_beistelltisch",3,2.55)
    Sound.skyline(pen,"x2",0.5,1.2,4,1.8,oak)
    Sound.slats(pen,"z2",-2.9,3.3,1.2,3.2,oak)
    Sound.panels(pen,"z1",-0.9,1.7,1.5,3.2,{ochre,ox},walnut)
    Sound.cloud(pen,-1.4,0,3.2,4.6,3.35,sand,3,0.18)
    Sound.cloud(pen,2,0.4,2.4,4.2,3.5,ochre,2,0.1)
    Sound.signal(pen,"z1",-2.45)
end

function Record.lock(pen)
    Sound.panels(pen,"x2",-1.5,1.5,0.3,2.9,{moss,ochre},walnut)
    Rooms.pendant(pen,0,0,2.7,0.2,copper,4)
end

function Record.machines(pen)
    for i=0,3 do Desks.rack(pen,-1.9+i*0.66,-1.2,0,17,i*2) end
    Desks.rack(pen,1.95,-1,0,8,3)
    for i=0,2 do pen:at(0,2.9,-1.2+i*0.06):box(-0.4,i*0.02,0,4.2,0.03,0.04,({black,0x7b3429,0x35586a})[i+1]) end
    Rooms.tube(pen,0,0.3,3.2,2.4,false,0x01dfeef2,5)
end

function Record.booth(pen)
    Sound.pane(pen,"x1",-0.65,1,1.7,1.4,walnut)
    Sound.panels(pen,"z1",-2,2,0.3,3.2,{ox,ochre},walnut)
    Sound.panels(pen,"x2",-2,2,0.3,3.2,{ochre,ox},walnut)
    Sound.diffuser(pen,"z2",0.4,0.5,2.6,2.4,oak)
    pen:put("klint_teppich_rund",-0.2,-0.3,0,0.002,0.75)
    pen:put("ton_mikro",-0.5,-0.4,90)
    Sound.stand(pen,-1.1,-0.5,90,true)
    pen:put("kneipe_barhocker",0.5,-0.4,-90)
    pen:put("klint_wohn_beistelltisch",1.4,-1.4)
    pen:put("kneipe_wasserglas",1.45,-1.35,0,0.55)
    Sound.trap(pen,1,-1,0.6,ox)
    Sound.cloud(pen,0,0,2.4,2.2,3.2,sand,1,0.12)
end

function Record.amps(pen)
    Sound.pane(pen,"z2",-0.81,1,1.9,1.4,walnut)
    for i=0,2 do pen:put("ton_amp",-3.3+i*1.7,-0.5,0) pen:put("ton_mikro",-3.25+i*1.7,0.15,180,0,0.7) end
    Sound.panels(pen,"z1",-4.3,4.3,0.9,3.2,{moss,ox,ochre},walnut)
    Sound.hooks(pen,"x2",-0.1,1.4,2)
    Rooms.pendant(pen,-1.5,0,2.9,0.2,copper,5)
    Rooms.pendant(pen,2.4,0,2.9,0.2,copper,5)
end

-- Musicians wait between takes: a deep seating group, the record wall and a small bar towards the pantry.
function Record.lounge(pen)
    pen:put("klint_teppich_crown",-2.4,1.3,0,0.002,1.25)
    pen:put("klint_wohn_couchtisch",-2.4,1.3,0,0.01)
    pen:put("klint_wohn_leinensofa",-2.4,3,180)
    pen:put("klint_wohn_leinensofa",-4.5,1.3,90)
    for s=-1,1,2 do pen:put("klint_wohn_sessel",-2.4+s*0.75,-0.5,s*-8) end
    pen:put("moewenhof_stehlampe",-4.6,3.3)
    Rooms.shelf(pen,"x1",-2.6,3.2,2.3,walnut,{0x8c3e32,0xd9a63f,0x35586a,0xe6dcc6,0x23282a,0x59634a})
    pen:put("moewenhof_plattenspieler",-5,-4.55,90,0.62)
    pen:at(-5,0,-4.55):box(0,0.3,0,0.5,0.6,0.6,walnut)
    pen:block(-5,-4.55,0.5,0.6,0.6)
    Keys.upright(pen,1.2,4.4,180,M.planks+0x7a4d2e)
    pen:put("klint_teppich_rund",3.4,-0.2,0,0.002,0.9)
    for i=-1,1,2 do pen:put("klint_wohn_sessel",3.4+i*1.1,-0.2,-i*90) end
    pen:put("klint_wohn_beistelltisch",3.4,-0.2)
    pen:put("zitrusbaum",4.9,4.5)
    pen:put("krankenhaus_gruenpflanze",-5,4.7)
    Rooms.pendant(pen,-2.4,1.3,2.5,0.4,copper,7)
    Rooms.pendant(pen,3.4,-0.2,2.5,0.34,copper,6)
    Rooms.pendant(pen,0.5,-3.8,2.7,0.3,copper,6)
end

function Record.pantry(pen)
    pen:lean("eigenheim_wandkueche","x2",2.9,0,0.02)
    pen:put("eigenheim_kochinsel",0.3,2.6,90)
    pen:put("polizei_kaffeeautomat",0.3,3.5,-90,0.92)
    pen:put("eigenheim_obstschale",0.3,2.1,0,0.92)
    for i=-1,1,2 do pen:put("kneipe_barhocker",-0.65,2.6+i*0.55,90) end
    pen:put("restaurant_tisch",0.2,-2.6)
    for i=-1,1,2 do for s=-1,1,2 do pen:put("restaurant_stuhl",0.2+i*0.4,-2.6+s*0.75,s==1 and 180 or 0) end end
    Rooms.pendant(pen,0.3,2.6,2.3,0.28,copper,6)
    Rooms.pendant(pen,0.2,-2.6,2.2,0.34,copper,6)
end

-- The corridor shows gold records and copper lamps. One wall carries the horn of the house as an old ship's siren.
function Record.way(pen)
    for i=0,5 do
        local k = pen:at(-10.2+i*3.9,pen.clear-0.5,0)
        k:tube(0,0,0,0,0.16,0,0.2,0.08,12,copper)
        k:tube(0,0,0,0,0.01,0,0.18,0.18,12,0x01ffe0aa)
        k:rod(0,0.16,0,0,0.5,0,0.01,black,4)
        pen:light(-10.2+i*3.9,pen.clear-0.7,0,5)
    end
    for i=0,4 do
        local k = pen:wall("z1",-4+i*1.15,1.35,0.4,0.01)
        k:box(0,0.4,0.015,0.72,0.82,0.03,brown)
        k:box(0,0.4,0.032,0.62,0.72,0.004,0xe6dcc6)
        k:tube(0,0.47,0.034,0,0.47,0.042,0.25,0.25,20,i%2==0 and M.lacquer+0xd9b45a or M.lacquer+0xb9bcb8)
        k:tube(0,0.47,0.042,0,0.47,0.046,0.08,0.08,12,0x7b3429)
        k:box(0,0.12,0.036,0.3,0.06,0.004,copper)
    end
    if pen.level.number>1 then return end
    local k = pen:at(pen.hw-1.3,0,0.2,-90)
    pen:block(pen.hw-1.3,0.2,0.5,0.5,1.5)
    k:box(0,0.4,0,0.42,0.8,0.42,walnut)
    local previous,r = {0,0.95,-0.3},0.07
    for i=1,7 do
        local t = i/7
        local point = {0,0.95+0.5*t*t,-0.3+0.85*t}
        local wide = 0.07+0.33*t^2.6
        k:tube(previous[1],previous[2],previous[3],point[1],point[2],point[3],r,wide,14,copper)
        previous,r = point,wide
    end
    k:tube(0,1.43,0.52,0,1.44,0.545,0.39,0.36,14,0x3b2015)
end

function Record.wash(pen) Rooms.washroom(pen,M.lacquer+0x5f3a2c) end

-- Cases, guitars on the wall and everything else that the hall borrows.
function Record.instruments(pen)
    local k = pen:wall("z1",0.6,0,3.4,0.02)
    k:box(0,1.55,0.02,6.6,0.12,0.04,walnut)
    for i=0,7 do
        local g = pen:wall("z1",-2.3+i*0.82,1.5,0.3,0.06)
        local tint = ({0x9a4f2a,0xd9a25a,0x23282a,0x7b3429,0xe3d3ab,0x35586a})[i%6+1]
        Form.plate(g,{{-0.02,-0.02,0.02},{0.03,-0.02,0.02}},-0.02,0.1,black)
        g:oval(0,-0.72,0.05,0.18,0.2,0.05,12,M.lacquer+tint)
        g:oval(0,-0.48,0.05,0.14,0.15,0.045,12,M.lacquer+tint)
        g:box(0,-0.12,0.075,0.05,0.6,0.03,brown)
        g:box(0,0.22,0.075,0.08,0.16,0.03,black)
        g:box(0,-0.6,0.1,0.05,0.34,0.012,i%2==0 and 0xe9e2cf or black)
    end
    for i=0,2 do pen:put("ton_amp",-3.9+i*0.95,2,180) pen:put("ton_amp",-3.9+i*0.95,2,180,0.64) end
    pen:put("speicher_case",-3.8,-0.2,90)
    pen:put("speicher_case",-3.8,-0.2,90,0.79)
    pen:put("ton_keys",0.6,2,180)
    Rooms.shelf(pen,"x1",1.6,1.4,2.3,walnut,{0x23282a,0x59634a,0x6f4a2f,0x7b3429})
    Rooms.tube(pen,-2.2,0,3.2,2.6,false,0x01ffe9c4,6)
    Rooms.tube(pen,2.4,0,3.2,2.6,false,0x01ffe9c4,6)
end

return Record
