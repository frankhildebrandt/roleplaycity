local M = require("games.linden.scenery.materials")
local Boards = require("games.linden.klint.fitout.boards")
local Safety = require("games.linden.klint.fitout.safety")
local Equipment = require("games.linden.klint.hospital.equipment")
local Scanner = require("games.linden.klint.hospital.scanner")
local Theatre = require("games.linden.klint.hospital.theatre")
local Therapy = require("games.linden.klint.hospital.therapy")
local Furnish = require("games.linden.klint.hospital.furnish")
local Bench = require("games.linden.klint.hospital.bench")
local C = {therapy=Therapy,lab=Bench}
local teal = 0x125359

local function cart(b,x,z,model)
    b:prop("krankenhaus_rollwagen",x,z)
    b:prop("krankenhaus_"..model,x,z,0,0.942)
end

local function basin(b,x,z)
    b:prop("krankenhaus_waschplatz",x-3.68,z-4.42)
    b:prop("krankenhaus_spender",x-2.85,z-4.81,0,1.34)
    b:prop("krankenhaus_schrank",x+3.68,z-4.49)
    b:prop("krankenhaus_schrank",x+3.68,z-2.36)
    b:prop("autohaus_treteimer",x-2.82,z-4.5)
end

-- What every treatment room keeps within reach of the couch.
local function supplies(b,wall)
    wall:part(Safety.gloves,-1.05)
    wall:part(Boards.status,0.55,{w=1.7,h=1,color=b.color,seed=b.floor*3+#b.props})
    wall:prop("krankenhaus_uhr",0.55,2.45)
    wall:part(Boards.chart,2.15,{color=b.color,seed=b.floor+#b.props})
end

local function patient(b,x,z,intensive)
    b:prop("krankenhaus_bett",x,z)
    b:prop("krankenhaus_kissen",x,z-0.74,0,0.761)
    b:prop("krankenhaus_infusionsstaender",x-1.04,z-0.64)
    b:prop("krankenhaus_nachttisch",x+1.15,z-0.74)
    b:prop(intensive and "krankenhaus_monitor_en" or "krankenhaus_blumen",x+1.15,z-0.74,0,0.797)
    b:prop("krankenhaus_wartestuhl",x+1.26,z+3.46,-90)
    b:prop("krankenhaus_versorgung",x,z-1.6,0,1.42)
    b:wall(x,1.12,z-1.72,2.2,2.24,0.24,teal)
    b:part(Furnish.lockers,x,0,z-1.84,180)
    b:box(x,2.25,z-1.72,2.26,0.03,0.3,0xb38a5a)
    b:box(x,1.96,z-1.58,1.5,0.05,0.06,0x01ffe7bd)
    if intensive then cart(b,x-1.35,z+0.86,"schale") end
end

function C.ward(b,x,z,wall)
    for s=-1,1,2 do patient(b,x+s*2.35,z-1.6,x<22 or z<35) end
    b:prop("krankenhaus_trennwand",x,z-1.62,90)
    b:prop("krankenhaus_tisch",x-3.35,z+3.49)
    b:prop("krankenhaus_zeitschrift_en",x-3.35,z+3.49,13,0.537)
    b:prop("krankenhaus_gruenpflanze",x+3.43,z+3.69)
    wall:part(Safety.gloves,-1.3)
    wall:part(Equipment.screen,0.9,b.color+0x01000000,0,1.95)
    wall:part(Boards.cork,0.9,{w=1.2,h=0.62,seed=b.floor*5+#b.props},0,-0.42)
    wall:prop("krankenhaus_bild",2.8,1.56)
end

function C.isolation(b,x,z,wall)
    patient(b,x,z-1.16,true)
    basin(b,x,z)
    b:prop("krankenhaus_trennwand",x+2.55,z+1,90)
    supplies(b,wall)
end

function C.exam(b,x,z,wall)
    basin(b,x,z)
    b:prop("krankenhaus_liege",x,z-0.94)
    b:prop("krankenhaus_untersuchungslicht",x-1.72,z-1.81,-90)
    b:prop("krankenhaus_hocker",x-1.87,z+0.08)
    b:prop("krankenhaus_infusionsstaender",x+1.29,z-1.86)
    cart(b,x+1.52,z+0.08,"monitor_en")
    b:prop("krankenhaus_trennwand",x+2.84,z+1.26,90)
    b:prop("krankenhaus_wartestuhl",x-3.65,z+2.13,90)
    supplies(b,wall)
end

function C.radiology(b,x,z,wall)
    C.exam(b,x,z,wall)
    b:part(Scanner.tube,x-0.2,0,z-0.95)
    Scanner.booth(b,x-2,z+2.63)
    b:part(Scanner.bucky,x+1.9,0,z-4.72)
    b:solid(x+1.9,1.3,z-4.62,0.5,2.6,0.3)
end

function C.theatre(b,x,z,wall)
    C.exam(b,x,z,wall)
    cart(b,x-2.22,z+0.84,"schale")
    Theatre(b,x,z)
end

function C.scan(b,x,z,wall)
    basin(b,x,z)
    b:solid(x,1.55,z-2.2,3.24,2.68,1.28)
    b:part(Scanner.gantry,x,0,z-2.2)
    b:wall(x,0.42,z+0.15,0.62,0.84,3.34,0xd9dcd3)
    b:box(x,0.06,z+0.15,0.7,0.12,3.4,teal)
    b:wall(x,0.9,z+0.15,0.68,0.12,4.14,0xe9e9e1)
    b:box(x,0.98,z+0.15,0.52,0.05,4.1,0x2f6a72)
    for s=-1,1,2 do b:box(x+s*0.35,0.9,z+0.15,0.02,0.03,4.1,0x8f9896) end
    b:prop("krankenhaus_kissen",x,z-1.3,0,1)
    b:box(x,1.02,z+0.5,0.6,0.02,0.16,0x3d4547)
    cart(b,x+2.47,z+0.64,"monitor_en")
    supplies(b,wall)
end

function C.infusion(b,x,z,wall)
    basin(b,x,z)
    for s=-1,1,2 do
        local u = x+s*2.5
        for j=-1,1 do
            local v = z+j*2.62
            b:prop("krankenhaus_wartestuhl",u,v,-90*s)
            b:prop("krankenhaus_infusionsstaender",u+0.94*s,v-0.18)
            cart(b,u,v+0.91,j==0 and "monitor_en" or "schale")
        end
    end
    b:prop("krankenhaus_trennwand",x,z,90)
    wall:part(Equipment.screen,0.2,b.color+0x01000000,0,1.95)
    wall:part(Boards.cork,2.6,{w=1.4,seed=b.floor+3})
    wall:part(Safety.gloves,-1.3)
end

return C
