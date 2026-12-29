local M = require("games.linden.scenery.materials")
local brass, charcoal, glass = M.lacquer+0xb99d68, 0x18272e, M.pane+0xe1ecf0
local oak, walnut, stone = M.planks+0x9a704e, M.planks+0x654333, M.concrete+0xcac1ae
local light = 0x01ffe9bc
local wallX, ceiling = 4.65, 4.25

-- Clerestory glass and slim bronze rails leave the skyline visible across the lift gallery.
local function glazing(b,x,a,c)
    local z,length = (a+c)/2,c-a
    b:wall(x,2,z,0.036,4,length,glass)
    b:box(x,0.103,z,0.126,0.206,length,charcoal)
    b:box(x,1.05,z,0.044,0.028,length,brass)
    b:box(x,4.075,z,0.175,0.35,length,walnut)
    local n = math.ceil(length/2.5)
    for i=0,n do
        b:box(x,1.998,a+i*length/n,0.076,3.98,0.048,charcoal)
    end
end

local function entry(b,s)
    local x = wallX*s
    glazing(b,x,4,13.8)
    glazing(b,x,18.2,20)
    glazing(b,x,25,40)
    b:box(x,3.35,16,0.206,1.8,1.9,walnut)
    for side=-1,1,2 do
        b:wall(x,ceiling/2,16+side*1.575,0.214,ceiling,1.25,walnut)
        b:box(x,1.25,16+side*0.99,0.242,2.50,0.08,brass)
    end
    b:box(x,2.832,16,0.255,0.667,3.21,charcoal)
    b:box(x,2.52,16,0.265,0.036,3.21,brass)
    b:sign(s<0 and "Chief of Police" or "Deputy Chief",x-s*0.144,2.83,16,0.244,-90*s,0xffe6bc)
    b:door(x,16,1.90,-90*s,"steel")
end

-- A self-contained washroom screens the lounge while the window side remains open.
local function privateBath(b,s)
    local x = 6.8*s
    b:wall(x,ceiling/2,25,4.30,ceiling,0.16,stone)
    for side=-1,1,2 do
        b:wall(x+side*2.15,ceiling/2,22.5,0.16,ceiling,5,walnut)
        b:wall(x+side*1.425,ceiling/2,20,1.45,ceiling,0.17,walnut)
    end
    b:box(x,3.35,20,1.40,1.80,0.17,walnut)
    b:box(x,2.699,19.902,1.005,0.391,0.041,charcoal)
    b:sign("WC",x,2.7,19.866,0.171,180,0xffe6bc)
    b:door(x,20,1.4,180,"privacy")
    b:prop("polizei_wc",x,24.49,180)
    b:prop("polizei_papierhalter",x+s*0.52,24.91,180,0.63)
    b:prop("krankenhaus_haltegriff",x,24.91,180,1.15)
    b:prop("polizei_waschbecken",x-s*1.777,21.77,90*s)
    b:prop("polizei_spiegel",x-s*2.06,21.77,90*s,1.18)
    b:prop("krankenhaus_spender",x-s*2.06,22.48,90*s,1.28)
    b:prop("motel_handtuchhalter",x-s*2.06,23.28,90*s,1.43)
    b:prop("krankenhaus_gruenpflanze",x+s*1.24,24.19,0)
    b:box(x,4.12,22.5,1.86,0.15,0.38,light)
    b:light(x,3.67,22.5,5.6,0xfff0d9,0.85)
    b:prop("eigenheim_buecherwand",9.28*s,22.45,90*s)
    b:prop("kcpd_clock",9.04*s,22.45,90*s,2.75)
end

-- A pendant with a recessed diffuser hangs above each work or seating group.
local function pendant(b,x,z,diameter)
    b:post(x,3.24,z,0.048,1.01,brass)
    b:post(x,3.19,z,diameter,0.165,charcoal,diameter*0.91,32)
    b:post(x,3.153,z,diameter,0.04,brass,nil,32)
    b:post(x,3.103,z,diameter-0.085,0.06,light,nil,32)
    b:light(x,2.98,z,7.8,0xffecd3,1.02)
end

local function carpet(b,x,z,w,d,tone)
    b:box(x,0.006,z,w,0.01,d,tone)
    b:box(x,0.012,z,w-0.28,0.005,d-0.28,0xbcaa86)
    b:box(x,0.016,z,w-0.354,0.005,d-0.354,tone)
end

local function desk(b,s,tone)
    local x = s*9.5
    carpet(b,x,11.3,6.42,5.58,tone)
    b:wall(x,0.389,11.1,3.65,0.778,1.24,walnut)
    b:box(x,0.774,11.1,3.87,0.088,1.35,oak)
    b:box(x,0.717,11.1,3.83,0.026,1.31,brass)
    b:box(x,0.423,11.722,2.63,0.502,0.025,tone)
    for t=-1,1,2 do
        b:box(x+t*1.352,0.428,11.734,0.031,0.560,0.028,brass)
        b:prop("autohaus_sessel",x+t*0.96,12.88,180+t*16,0.019)
    end
    b:prop("polizei_drehstuhl",x,9.91,0,0.019)
    b:prop("kcpd_laptop",x,11.11,179,0.818)
    b:prop("kcpd_report",x+0.78*s,10.96,163,0.818)
    b:prop("kcpd_radio",x-1.42*s,10.93,180,0.818)
    b:prop("polizei_schreibtischlampe",x+1.51*s,11.32,169,0.818)
    b:prop("kcpd_files",x-0.82*s,11.3,184,0.818)
    if s<0 then b:prop("kcpd_chief",x,11.60,0,0.818)
    else b:prop("polizei_becher",x+0.42,10.79,180,0.818) end
    pendant(b,x,11.1,1.65)
end

-- The two freestanding library piers frame the skyline behind each chair.
local function library(b,s)
    local x = s*9.5
    for side=-1,1,2 do
        local u = x+side*2.81
        b:wall(u,ceiling/2,6.24,2.45,ceiling,0.22,walnut)
        b:prop("eigenheim_buecherwand",u,6.56,0)
        b:box(u,2.35,6.565,2.31,0.105,0.54,oak)
        b:box(u,2.29,6.811,2.18,0.024,0.042,light)
        for i=-5,5 do b:box(u+i*0.208,3.27,6.391,0.096,1.72,0.133,oak) end
        b:prop("krankenhaus_gruenpflanze",u-side*0.56,7.665,0)
    end
    b:light(x,3.66,6.75,6.5,0xffe6bd,0.81)
end

local function lounge(b,s,tone)
    local x = s*9.54
    local sofa = s<0 and "eigenheim_leinensofa" or "eigenheim_samtsofa"
    carpet(b,x,31.24,6.41,5.24,tone)
    b:prop(sofa,x+s*2.19,31.24,-90*s,0.019)
    for t=-1,1,2 do
        b:prop("motel_sessel",x-s*1.77,31.24+t*0.985,90*s+t*s*23,0.019)
    end
    b:prop("moewenhof_stehlampe",x+s*2.51,33.39,0)
    b:solid(x,0.23,31.24,1.17,0.46,1.17)
    b:post(x,0.018,31.24,0.956,0.39,walnut,0.688,24)
    b:post(x,0.4,31.24,1.32,0.03,brass,nil,32)
    b:post(x,0.43,31.24,1.32,0.05,stone,nil,32)
    b:prop("krankenhaus_blumen",x,31.24,0,0.48)
    b:prop("polizei_becher",x-0.382,31.37,90,0.48)
    pendant(b,x,31.24,1.14)
    b:prop("kcpd_map",6.8*s,25.09,0,1.48)
    for i=-1,1 do b:prop("polizei_kuechenblock",6.8*s+i*1.2,25.45,0) end
    b:prop("polizei_kaffeeautomat",5.6*s,25.45,0,0.916)
    b:prop("polizei_spuele",8*s,25.45,0,0.916)
    b:prop("restaurant_vase",6.53*s,25.51,0,0.916)
end

local function council(b,s)
    local x = s*10.54
    b:wall(x,0.38,36.74,1.32,0.76,3.7,walnut)
    b:box(x,0.732,36.74,1.57,0.038,3.85,brass)
    b:box(x,0.78,36.74,1.62,0.068,3.9,oak)
    for t=-1,1,2 do
        for i=-1,1 do b:prop("autohaus_sessel",x+t*1.37,36.74+i*1.26,-90*t) end
        b:prop("kcpd_report",x+0.56*t,36.74+1.23*t,90*t,0.814)
        b:prop("polizei_becher",x+0.40*t,36.74-1.31*t,90*t,0.814)
    end
    b:prop("polizei_aufnahmegeraet",x,36.74,0,0.814)
    b:prop("krankenhaus_gruenpflanze",12.91*s,39.12,0)
    pendant(b,x,36.74,1.05)
end

return function(b)
    for s=-1,1,2 do
        local tone = s<0 and 0x233d51 or 0x36554f
        entry(b,s)
        library(b,s)
        desk(b,s,tone)
        privateBath(b,s)
        lounge(b,s,tone)
        council(b,s)
        for _,z in ipairs({17,24}) do
            b:box(11.62*s,4.142,z,2.92,0.105,0.21,light)
            b:light(11.62*s,3.78,z,7.4,0xffebce,0.92)
        end
        for _,x in ipairs({5.14,13.36}) do
            b:box(x*s,4.164,22,0.29,0.163,35.08,walnut)
            b:box(x*s,4.079,22,0.08,0.033,35.04,light)
        end
    end
end
