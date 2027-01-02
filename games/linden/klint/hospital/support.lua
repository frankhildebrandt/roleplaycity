local Boards = require("games.linden.klint.fitout.boards")
local Equipment = require("games.linden.klint.hospital.equipment")
local S = {}
local teal,oak,light = 0x125359,0xb38a5a,0x01fff4dd

function S.office(b,x,z,wall)
    b:prop("polizei_schreibtisch",x,z)
    b:prop("polizei_drehstuhl",x,z+1.05,180)
    b:prop("krankenhaus_bildschirm_en",x,z-0.18,-8,0.77)
    b:prop("krankenhaus_tastatur_en",x,z+0.19,0,0.77)
    b:prop("krankenhaus_aufnahmemappe_en",x-0.62,z+0.1,10,0.77)
    b:prop("polizei_schreibtischlampe",x+0.62,z-0.15,30,0.77)
    for s=-1,1,2 do
        b:prop("krankenhaus_wartestuhl",x+s*0.56,z-1.11,-s*12)
        wall:prop("polizei_regal",-2.4+s*0.69,0,0.24)
        wall:prop("klint_files",-2.4+s*0.62,1.91,0.24)
        wall:part(Equipment.binders,-2.4+s*0.69,b.floor+s+2,0.26,1.06)
    end
    wall:part(Boards.cork,1.7,{w=1.5,seed=b.floor*3+#b.props})
    b:prop("krankenhaus_gruenpflanze",x+3.45,z+2.24)
end

function S.meeting(b,x,z,wall)
    wall:part(Boards.status,-0.6,{w=2.3,h=1.15,color=b.color,seed=b.floor+#b.props})
    wall:part(Equipment.screen,1.6,b.color+0x01000000,0,1.6)
    for s=-1,1,2 do
        b:prop("polizei_besprechungstisch",x,z+s*1.07)
        b:prop("krankenhaus_aufnahmemappe_en",x+0.22*s,z+s*1.07,90*s,0.77)
        for i=-1,1 do b:prop("polizei_stuhl",x+1.23*s,z+i*1.22,-90*s) end
    end
    b:prop("klint_laptop",x,z-1.83,0,0.77)
    b:prop("krankenhaus_wasserspender",x-3.46,z-2.21)
    b:prop("krankenhaus_gruenpflanze",x+3.46,z-2.21)
end

function S.locker(b,x,z,wall)
    wall:part(Boards.cork,-3.9,{w=1.2,seed=b.floor})
    for i=-4,4 do b:prop("polizei_schliessfach",x+i*0.61,z-2.88) end
    for s=-1,1,2 do
        b:prop("polizei_umkleidebank",x+s*1.16,z-1.33)
        b:prop("polizei_umkleidebank",x+s*1.16,z+1.83,180)
        b:prop("polizei_transportkoffer",x+s*3.23,z+2.49)
    end
end

-- Two tables in the open part of a storey or in a room of their own.
function S.seating(b,x,z)
    b:prop("krankenhaus_wasserspender",x+3,z-2.33)
    b:prop("krankenhaus_gruenpflanze",x-3,z-2.23)
    for s=-1,1,2 do
        local u = x+s*1.94
        b:prop("krankenhaus_tisch",u,z)
        b:prop("krankenhaus_zeitschrift_en",u,z,15*s,0.537)
        for t=-1,1,2 do
            b:prop("krankenhaus_wartestuhl",u,z+t,90+t*90)
            b:prop("krankenhaus_wartestuhl",u+t,z,-90*t)
        end
    end
end

function S.lounge(b,x,z,wall)
    S.seating(b,x,z)
    wall:prop("klint_bild_gezeiten",0,1.5)
    wall:part(Boards.cork,3.2,{w=1.2,seed=b.floor+#b.props})
end

-- The crew leaves its lunch boxes on a short row of kitchen units.
function S.pantry(b,x,z,wall)
    S.seating(b,x,z)
    for i=-1,1 do wall:prop("polizei_kuechenblock",i*1.21,0,0.37) end
    wall:prop("polizei_spuele",0,0.916,0.37)
    wall:prop("polizei_kaffeeautomat",-1.3,0.916,0.33)
    wall:prop("eigenheim_obstschale",1.2,0.916,0.37)
    wall:prop("polizei_wandregal",0.9,1.7)
    wall:part(Boards.cork,3.3,{w=1.2,seed=b.floor+#b.props})
end

function S.washroom(b,x)
    b:prop("polizei_wc",x-1,20.33,180)
    b:prop("polizei_papierhalter",x-1.88,20,90,0.65)
    b:prop("krankenhaus_haltegriff",x-1.88,19.86,90,1.13)
    b:prop("polizei_waschbecken",x+1,20.59,180)
    b:prop("polizei_spiegel",x+1,20.89,180,1.19)
    b:prop("krankenhaus_spender",x+0.36,20.88,180,1.27)
    b:prop("autohaus_treteimer",x+1.54,20.47)
    b:box(x,3.83,18.5,1.94,0.12,0.36,light)
    b:light(x,3.45,18.5,4.52,0xfff8e6,0.78)
end

-- Keep the vase on the raised counter and the writing area within reach from the aisle.
function S.desk(b,x,z)
    local worktop,counter = 0.805,1.083
    b:prop("krankenhaus_empfang",x,z)
    b:prop("krankenhaus_klingel",x+0.64,z+0.18,0,counter)
    b:prop("krankenhaus_blumen",x-1.66,z+0.22,0,counter)
    b:prop("krankenhaus_bildschirm_en",x-0.55,z-0.12,180,worktop)
    b:prop("krankenhaus_tastatur_en",x-0.55,z-0.36,180,worktop)
    b:prop("krankenhaus_hocker",x-0.55,z-1.26)
    b:prop("krankenhaus_klemmbrett_en",x+1.5,z+0.2,12,worktop)
end

function S.lobby(b,floors)
    b:box(42,1.96,32.15,5.25,2.86,0.09,teal)
    for level=0,#floors do
        local y = 0.86+level*0.435
        b:box(39.89,y,32.21,0.63,0.41,0.04,floors[level][2])
        b:sign(tostring(level),39.89,y,32.24,0.233,0)
        b:sign(floors[level][1],42.29,y,32.21,0.224,0)
    end
    S.desk(b,34,37.35)
    b:box(34,3.02,37.28,5.08,0.72,0.22,teal)
    for s=-1,1,2 do b:rod(34+s*2.1,3.38,37.28,34+s*2.1,3.93,37.28,0.016,0xa9b0ae,6) end
    b:sign("Reception",34,3.02,37.41,0.33,0)
    for s=-1,1,2 do
        local x = 34+s*7.42
        for t=-1,1,2 do
            for i=-2,2 do b:prop("krankenhaus_wartestuhl",x+i*0.82,40+t*1.77,90+t*90) end
        end
        b:prop("krankenhaus_tisch",x,40)
        b:prop("krankenhaus_zeitschrift_en",x,40,9,0.537)
        b:prop("krankenhaus_gruenpflanze",x+s*2.9,43.32)
        b:prop("krankenhaus_wasserspender",x+s*2.9,37.58)
    end
    b:box(34,0.009,43.14,4.54,0.018,2.14,teal)
    for s=-1,1,2 do b:box(34+s*2.05,0.02,43.14,0.058,0.008,2.1,oak) end
end

return S
