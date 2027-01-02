local F = require("games.linden.klint.kcpd.lobby.fittings")
local E = require("games.linden.klint.kcpd.equipment")
local Boards = require("games.linden.klint.fitout.boards")
local Safety = require("games.linden.klint.fitout.safety")

local function camera(b, x, z)
    b:post(x, 4.09, z, 0.39, 0.16, 0xd7d3c7, nil, 12)
    b:post(x, 4.03, z, 0.32, 0.06, F.steel, nil, 12)
    b:post(x, 3.94, z, 0.19, 0.09, 0x15223343, 0.31, 12)
    b:post(x, 3.91, z, 0.06, 0.03, 0x15223343, 0.19, 12)
end

-- The two fixed grilles leave a clear view over the low concrete plinth.
local function grille(b,a,c)
    local x,w = (a+c)/2,c-a
    b:solid(x,1.25,44,w,2.5,0.16)
    b:box(x,0.33,44,w,0.66,0.18,F.steel)
    b:box(x,0.67,44,w,0.062,0.21,F.brass)
    local n = math.ceil(w/0.165)
    for i=0,n do b:box(a+i*w/n,1.59,44,0.035,1.83,0.054,F.steel) end
    b:box(x,1.08,44,w,0.049,0.067,F.steel)
end

local function holding(b)
    F.wall(b,-13.5,40,9,0.2)
    F.partition(b,0,40,-9,-2,-4.75,1.9,"steel","CUSTODY")
    F.wall(b,0,39.86,4,0.22)
    F.partition(b,0,40,2,4,3,1.5,"steel","BOOKING")
    for s=-1,1,2 do b:wall(s*17.65,2.1,42,0.14,4.2,4,F.chalk) end
    for _, x in ipairs({-16, 0, 16}) do camera(b, x, 40.66) end
    for _, x in ipairs({-14, -5, 4, 13}) do F.lamp(b, x, 42) end
    for i = 1, 7 do
        local x = (i - 4) * 5
        local west = i == 1 and -18 or x - 2.5
        local east = i == 7 and 18 or x + 2.5
        grille(b,west+0.12,x-0.78)
        grille(b,x+0.78,east-0.12)
        b:door(x,44,1.52,180,"bars")
        b:wall((west+east)/2,3.37,44,east-west,1.76,0.2,F.navy)
        b:box((west+east)/2,2.58,43.875,east-west+0.01,0.053,0.064,F.brass)
        b:sign("0"..i,x,3.09,43.87,0.38,180)
        b:box(x,2.48,43.87,1.32,0.073,0.21,F.light)
        for _,u in ipairs({west+0.07,x-0.78,x+0.78,east-0.07}) do
            b:box(u,1.245,44,0.14,2.49,0.22,F.steel)
        end
        if i > 1 then F.wall(b, west, 47, 0.2, 6) end
        b:prop("polizei_pritsche", x - 1.86, 47, 90)
        b:prop("polizei_kopfkissen", x - 1.86, 47.69, 90, 0.47)
        b:prop("polizei_wolldecke", x - 1.86, 46.33, 90, 0.47)
        b:prop("polizei_sanitaermodul", x + 1.58, 49.12, 180)
        b:prop("polizei_sichtschutz", x + 1.78, 47.5, 180)
        b:prop("polizei_zellenlicht", x, 46.98, 0, 4.11)
        b:light(x, F.lampHeight, 46.98, 4.6, 0xd7e9ef, 0.91)
        for j = -6, 6 do b:box(x + j * 0.35, 3.28, 49.67, 0.04, 1.94, 0.06, F.steel) end
    end
    b:wall(0, 1.16, 49.71, 35.8, 2.32, 0.16, F.chalk)
    for _, side in ipairs({-1, 1}) do b:wall(side * 17.74, 2.12, 46.92, 0.16, 4.24, 5.8, F.chalk) end
end

-- The desk is backed by the stair enclosure. Both ends open onto the cell gallery.
local function desk(b)
    b:box(0,2.08,40.02,3.95,4.16,0.18,F.navy)
    b:sign("BOOKING",0,2.73,40.144,0.288,0)
    b:box(0,2.49,40.135,3.22,0.036,0.052,F.brass)
    b:prop("kcpd_clock",0,40.128,0,3.54)
    for s=-1,1,2 do
        local x = 1.02*s
        b:prop("kcpd_counter",x,41.98,0)
        b:prop("polizei_drehstuhl",x,40.86,0)
        b:prop("kcpd_laptop",x,41.94,180,1.04)
        b:prop("kcpd_report",x-0.61,42.11,8,1.04)
        b:prop("kcpd_radio",x+0.55,41.93,177,1.04)
        b:box(x,3.23,41.04,0.042,2.04,0.044,F.steel)
    end
    b:box(0,3.27,41.04,3.89,0.13,0.48,F.steel)
    b:box(0,3.19,41.04,3.72,0.031,0.33,F.light)
    b:light(0,2.94,41,4.8,0xffdeb6,1.04)
end

-- Opposite the cells hang the cell list, the telephone and the bar that prisoners are fastened to.
local function gallery(b)
    b:part(E.bar,-15.4,0,40.11,0,3.6)
    b:part(E.phone,-12.5,0,40.11,0)
    b:part(Boards.status,-9.9,0,40.11,0,{w=2.3,h=1.1,color=F.navy,seed=7})
    b:part(Safety.cabinet,-7.4,0,40.11,0)
    b:part(Safety.callPoint,-6.9,0,40.11,0)
    b:box(0,0.004,43.05,35.4,0.008,0.07,0xd9a441)
end

return function(b)
    require("games.linden.klint.kcpd.lobby.intake")(b)
    holding(b)
    desk(b)
    gallery(b)
end
