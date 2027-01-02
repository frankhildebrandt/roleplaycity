local M = require("games.linden.scenery.materials")
local plaster,tile = M.plaster+0xddd4c3,M.concrete+0xbdccc6

-- The two doors face a common aisle. Rooms flank the foyer in halls and the back passage in shops.
local function partition(b,s,z)
    local x,u = s*(b.half-5.4),s*(b.half-2.7)
    local paint = s<0 and plaster or tile
    local trim = b.design.trim
    local endZ = z+(b.design.shop and 2.7 or -2.7)
    b:wall(s*(b.half-2.71),1.62,endZ,5.38,3.24,0.18,paint)
    local skirt = b.design.shop and 0.105 or -0.105
    b:box(s*(b.half-2.71),0.11,endZ+skirt,5.38,0.22,0.03,trim)
    b:box(u,3.28,z,5.52,0.16,5.6,trim)
    b:box(u,3.16,z,1.48,0.09,0.43,0x01fff2d6)
    b:light(u,2.8,z,5,0xfff0d7,0.97)
    for t=-1,1,2 do
        b:wall(x,1.62,z+t*1.75,0.18,3.24,1.9,paint)
        b:box(x-s*0.105,0.11,z+t*1.785,0.03,0.22,1.82,trim)
        b:box(x,1.23,z+t*0.845,0.27,2.46,0.1,trim)
    end
    b:wall(x,2.845,z,0.18,0.79,1.6,paint)
    b:box(x,2.78,z,0.25,0.45,1.82,trim)
    b:sign(s<0 and "Office" or "WC",x-s*0.13,2.78,z,0.21,-s*90,0xffedc4)
    b:door(s<0 and 2 or 3,x,z,1.6,-s*90,s<0 and "oak" or "privacy")
end

local function office(b,x,z)
    b:prop("polizei_schreibtisch",x-0.37,z,-90)
    b:prop("polizei_drehstuhl",x-1.47,z,90)
    b:prop("klint_laptop",x-0.37,z,-90,0.761)
    b:prop("klint_files",x-0.37,z+0.63,-83,0.761)
    b:prop("polizei_schreibtischlampe",x-0.17,z-0.72,-58,0.761)
    b:prop("polizei_stuhl",x+0.77,z-0.64,-90)
    b:prop("krankenhaus_gruenpflanze",x-1.93,z+1.95)
    b:prop("kcpd_clock",x,z-2.58,0,1.91)
    b:wall(x,0.51,z+2.21,2.34,1.02,0.64,M.planks+0x76513c)
    for i=-1,1 do
        b:box(x+i*0.76,0.51,z+1.88,0.73,0.92,0.05,b.design.trim)
        b:box(x+i*0.76,0.78,z+1.83,0.26,0.044,0.055,0xba985d)
    end
    b:prop("klint_files",x-0.47,z+2.16,165,1.025)
    if b.design.safe then b:prop("kcpd_safe",x-1.85,z-1.93) end
end

local function washroom(b,x,z)
    b:box(x,0.008,z,5.22,0.016,5.22,tile)
    b:prop("polizei_wc",x+2.06,z-0.48,-90,0.016)
    b:prop("polizei_papierhalter",x+2.59,z+0.15,-90,0.67)
    b:prop("krankenhaus_haltegriff",x+2.59,z-0.48,-90,1.14)
    b:prop("polizei_waschbecken",x-0.53,z-2.27,0,0.016)
    b:prop("polizei_spiegel",x-0.53,z-2.59,0,1.18)
    b:prop("krankenhaus_spender",x+0.2,z-2.59,0,1.31)
    b:prop("autohaus_treteimer",x-1.48,z-2.23,0,0.016)
    b:box(x-0.53,2.15,z-2.52,1.13,0.076,0.17,0x01fff3dc)
    b:prop("mode_haus_haken",x,z+2.57,180,1.52)
end

return function(b)
    local z = b.design.shop and 2.7-b.depth or -2.7
    for s=-1,1,2 do partition(b,s,z) end
    office(b,2.7-b.half,z)
    washroom(b,b.half-2.7,z)
end
