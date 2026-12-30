local M = require("games.linden.scenery.materials")
local C = {}
local ceramic,teal,steel = 0xe6e9df,0x125359,M.iron+0x707b7e

local function cart(b,x,z,model)
    b:prop("krankenhaus_rollwagen",x,z)
    b:prop("krankenhaus_"..model,x,z,0,0.942)
end

local function basin(b,x,z)
    b:prop("krankenhaus_waschplatz",x-3.68,z-4.49)
    b:prop("krankenhaus_spender",x-2.85,z-4.81,0,1.3)
    b:prop("krankenhaus_schrank",x+3.68,z-4.49)
    b:prop("krankenhaus_schrank",x+3.68,z-2.36)
end

local function patient(b,x,z,intensive)
    b:prop("krankenhaus_bett",x,z)
    b:prop("krankenhaus_kissen",x,z-0.74,0,0.761)
    b:prop("krankenhaus_infusionsstaender",x-1.04,z-0.64)
    b:prop("krankenhaus_nachttisch",x+1.15,z-0.74)
    b:prop(intensive and "krankenhaus_monitor" or "krankenhaus_blumen",x+1.15,z-0.74,0,0.797)
    b:prop("krankenhaus_wartestuhl",x+1.26,z+3.46,-90)
    b:prop("krankenhaus_versorgung",x,z-1.6,0,1.42)
    b:wall(x,1.12,z-1.72,2.2,2.24,0.24,teal)
    if intensive then cart(b,x-1.35,z+0.86,"schale") end
end

function C.ward(b,x,z)
    for s=-1,1,2 do patient(b,x+s*2.35,z-1.6,x<22 or z<35) end
    b:prop("krankenhaus_trennwand",x,z-1.62,90)
    b:prop("krankenhaus_tisch",x-3.35,z+3.49)
    b:prop("krankenhaus_zeitschrift",x-3.35,z+3.49,13,0.537)
    b:prop("krankenhaus_gruenpflanze",x+3.43,z+3.69)
end

function C.isolation(b,x,z)
    patient(b,x,z-1.16,true)
    basin(b,x,z)
    b:prop("krankenhaus_trennwand",x+2.55,z+1,90)
    b:prop("autohaus_treteimer",x-3.6,z-3.52)
end

function C.exam(b,x,z)
    basin(b,x,z)
    b:prop("krankenhaus_liege",x,z-0.94)
    b:prop("krankenhaus_untersuchungslicht",x-1.72,z-1.81,-90)
    b:prop("krankenhaus_hocker",x-1.87,z+0.08)
    b:prop("krankenhaus_infusionsstaender",x+1.29,z-1.86)
    cart(b,x+1.52,z+0.08,"monitor")
    b:prop("krankenhaus_trennwand",x+2.84,z+1.26,90)
    b:prop("krankenhaus_wartestuhl",x-3.65,z+2.13,90)
end

function C.radiology(b,x,z)
    C.exam(b,x,z)
    b:box(x,3.54,z-0.95,6.6,0.14,0.24,steel)
    b:box(x,2.94,z-0.95,0.33,1.24,0.33,teal)
    b:box(x,2.39,z-0.95,0.9,0.52,0.67,ceramic)
    b:box(x,2.08,z-0.95,0.46,0.13,0.41,teal)
    b:wall(x-2,1.05,z+2.63,2.65,2.1,0.17,teal)
    b:box(x-2,1.59,z+2.63,1.94,0.65,0.19,0x354c56)
end

function C.theatre(b,x,z)
    C.exam(b,x,z)
    cart(b,x-2.22,z+0.84,"schale")
    b:box(x,0.006,z-0.8,5.75,0.012,5.7,M.lacquer+0x709a95)
    b:rod(x,3.43,z,x,3.96,z,0.12,steel)
    for s=-1,1,2 do
        b:rod(x,3.53,z,x+s*0.99,2.91,z-0.78,0.07,steel)
        b:rod(x+s*0.99,2.92,z-0.78,x+s*0.99,2.77,z-0.78,0.51,ceramic,20)
        for i=0,5 do
            local a = i*math.pi/3
            local u,v = x+s*0.99+0.29*math.cos(a),z-0.78+0.29*math.sin(a)
            b:rod(u,2.77,v,u,2.72,v,0.11,0x01eeffff,10)
        end
    end
    b:light(x,2.61,z-0.78,4,0xf2ffff,1.22)
end

-- A segmented gantry leaves the bore open above the sliding examination table.
function C.scan(b,x,z)
    basin(b,x,z)
    b:wall(x,0.26,z-2.2,3.3,0.52,1.36,teal)
    b:solid(x,1.55,z-2.2,3.24,2.68,1.28)
    for i=0,23 do
        local a,c = math.pi*i/12,math.pi*(i+1)/12
        local u,v = x+1.2*math.cos(a),1.58+1.2*math.sin(a)
        local l,m = x+1.2*math.cos(c),1.58+1.2*math.sin(c)
        b:rod(u,v,z-2.2,l,m,z-2.2,0.52,ceramic)
        b:rod(u,v,z-1.69,l,m,z-1.69,0.052,0x014bd3dc)
    end
    b:wall(x,0.42,z+0.15,0.77,0.84,3.34,teal)
    b:wall(x,0.92,z+0.15,0.96,0.16,4.14,ceramic)
    b:prop("krankenhaus_kissen",x,z-1.13,0,1)
    cart(b,x+2.47,z+0.64,"monitor")
end

function C.lab(b,x,z)
    for i=-2,2 do
        b:prop("polizei_kuechenblock",x+i*1.22,z-2.36)
        b:prop(i%2==0 and "krankenhaus_schale" or "krankenhaus_monitor",x+i*1.22,z-2.36,0,0.92)
    end
    b:wall(x,0.47,z,4.54,0.94,1.24,teal)
    b:box(x,0.96,z,4.62,0.075,1.32,ceramic)
    for i=-1,1 do
        b:prop("krankenhaus_hocker",x+i*1.54,z+1.24)
        b:prop("krankenhaus_klemmbrett",x+i*1.54,z+0.32,9,1)
        for j=-2,2 do
            local u = x+i*1.54+j*0.13
            b:rod(u,1,z-0.21,u,1.22,z-0.21,0.046,0x94bbbd)
            b:rod(u,1.22,z-0.21,u,1.26,z-0.21,0.05,0xc55840)
        end
    end
end

function C.infusion(b,x,z)
    basin(b,x,z)
    for s=-1,1,2 do
        local u = x+s*2.5
        for j=-1,1 do
            local v = z+j*2.62
            b:prop("krankenhaus_wartestuhl",u,v,-90*s)
            b:prop("krankenhaus_infusionsstaender",u+0.94*s,v-0.18)
            cart(b,u,v+0.91,j==0 and "monitor" or "schale")
        end
    end
    b:prop("krankenhaus_trennwand",x,z,90)
end

function C.therapy(b,x,z)
    for s=-1,1,2 do
        local u = x+s*0.55
        b:rod(u,1,z-2.65,u,1,z+2.65,0.051,steel)
        b:solid(u,0.5,z,0.1,1,5.3)
        for i=-1,1 do b:rod(u,0,z+i*2.46,u,1,z+i*2.46,0.054,teal) end
        b:box(x+s*2.4,0.013,z,1.6,0.026,4.8,0x588f94)
        b:prop("polizei_umkleidebank",x+s*3.93,z,90)
    end
end

return C
