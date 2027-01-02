-- Ground floor: hall with reception, waiting area, five rooms for private talks, washrooms and the assembly hall.
local F = require("games.linden.klint.kcpd.lobby.fittings")
local O = require("games.linden.klint.civic.ornament")
local Boards = require("games.linden.klint.fitout.boards")
local counter = require("games.linden.klint.civic.counter")
local Site = require("games.linden.klint.townhall.site")
local X = require("games.linden.klint.townhall.fixtures")
local assembly = require("games.linden.klint.townhall.assembly")
local front,rear,pitch = -Site.d/2+0.27,Site.d/2-0.27,3.68
local pictures = {"gezeiten","viadukt","reede","kupfer","horizont"}

local function reception(b)
    local x,z = 0.2,5.6
    b:part(counter,x,0,z,180,{panel=b.finish.panel,trim=b.site.trim})
    b:solid(x,0.52,z,4.08,1.04,0.87)
    for s=-1,1,2 do
        local u = x+s*1.02
        b:prop("polizei_drehstuhl",u,z+1.12,180)
        b:prop("klint_laptop",u,z,0,1.04)
        b:prop(s==1 and "klint_files" or "restaurant_klingel",u+s*0.68,z-0.09,180,1.04)
    end
    b:part(O.files,2.86,0,7.9,-90,3)
    b:solid(2.86,0.75,7.9,0.66,1.5,1.5)
    b:part(O.seal,0,0,-4.6,180,b.site.trim)
    b:prop("kcpd_clock",3.18,3.2,-90,2.5)
    b:prop("krankenhaus_gruenpflanze",2.6,-8.5)
    b:prop("krankenhaus_gruenpflanze",-2.1,-8.5)
    b:prop("lindwurm_matte",0,-8.2)
    b:prop("klint_bild_fassade",3.166,-2.4,-90,1.5)
    b:prop("klint_bild_werft",-2.69,-1.3,90,1.5)
    for _,z in ipairs({-4,1.9}) do
        b:box(0.25,4.09,z,6,0.26,0.38,b.finish.ceiling)
        b:box(3.17,2.1,z,0.1,4.2,0.36,b.finish.panel)
        b:box(-2.67,2.1,z,0.1,4.2,0.36,b.finish.panel)
    end
    X.globe(b,0,-6.6)
    X.globe(b,0,-1.4)
    X.globe(b,0.2,4.2)
end

-- Twelve seats in two rows, in sight of the reception.
local function waiting(b)
    for i=0,5 do
        local x = -8.05+i*0.83
        b:prop("krankenhaus_wartestuhl",x,8.7,180)
        b:prop("krankenhaus_wartestuhl",x,5.5,0)
    end
    for s=-1,1,2 do
        b:prop("friseur_couchtisch",-5.97+s*1.1,7.1)
        b:prop("krankenhaus_zeitschrift_en",-5.97+s*1.1,7.04,s*20,0.494)
    end
    b:prop("krankenhaus_gruenpflanze",-3.1,8.7)
    b:prop("krankenhaus_wasserspender",-8.76,4.1,90)
    X.globe(b,-5.9,6.9)
    X.globe(b,-7,3.4,5.4,0.8)
end

-- A round table for four behind a solid door. The lower sashes are frosted.
local function talks(b)
    for i=1,5 do
        local z = (i-3)*pitch
        F.partition(b,1,-11.1,math.max(front,z-pitch/2),math.min(rear,z+pitch/2),z,1.2,"privacy")
        X.number(b,-11.1,z,90,tostring(i))
        if i<5 then F.wall(b,-13.47,z+pitch/2,4.54,0.16) end
        local x = -14
        b:prop("restaurant_rundtisch",x,z)
        for _,sx in ipairs({-1,1}) do
            for _,sz in ipairs({-1,1}) do
                b:prop("polizei_stuhl",x+sx*0.68,z+sz*0.72,sx*(sz==1 and -135 or -45))
            end
        end
        b:prop("klint_form",x,z,i*35,0.772)
        b:prop("krankenhaus_tuchbox",x+0.2,z-0.24,i*50,0.772)
        b:prop("klint_bild_"..pictures[i],-13.4,z+pitch/2-(i<5 and 0.1 or 0.13),180,1.6)
        b:prop("krankenhaus_gruenpflanze",-15.35,z+1.38)
        X.globe(b,x,z,4.6,0.85)
    end
    X.globe(b,-9.95,-6.6,4.8,0.8)
    X.globe(b,-9.95,0,4.8,0.8)
    b:part(Boards.cork,-9,0,-2.2,-90,{w=1.7,seed=7})
end

local function basin(b,x,z)
    b:prop("polizei_waschbecken",x,z,0)
    b:prop("polizei_spiegel",x,z-0.25,0,1.2)
    b:prop("krankenhaus_spender",x+0.56,z-0.25,0,1.27)
end

local function toilet(b,x,z,side)
    b:prop("polizei_wc",x,z)
    b:prop("polizei_papierhalter",x+side*0.5,z-0.37,0,0.72)
    b:prop("krankenhaus_haltegriff",x,z-0.37,0,1.13)
end

-- The room off the corridor has space to turn a wheelchair.
local function washrooms(b)
    F.wall(b,-6.3,(front-4.7)/2,0.16,-4.7-front)
    F.partition(b,1,-2.7,front,-4.52,-6.9,1.2,"privacy","WC")
    toilet(b,-7.95,-8.75,1)
    basin(b,-6.85,-8.9)
    toilet(b,-5.75,-8.75,1)
    basin(b,-3.3,-8.9)
    b:prop("autohaus_treteimer",-4.3,-8.95)
    b:prop("autohaus_treteimer",-6.7,-5)
    X.globe(b,-7.5,-6.8,4,0.75)
    X.globe(b,-4.5,-6.8,4.6,0.8)
end

return function(b)
    reception(b)
    waiting(b)
    talks(b)
    washrooms(b)
    assembly(b)
end
