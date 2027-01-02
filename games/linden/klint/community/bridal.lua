local M = require("games.linden.scenery.materials")
local Shop = require("games.linden.klint.community.shop")
local sage,ivory,brass = 0x426456,0xffefda,0xcda575
local Bridal = {shop=true,skin=M.exterior(M.plaster)+0xe6d6ba,trim=sage,floor=M.planks+0xe0c3a3}

-- Two fitting rooms share the rear partition with the office and washroom.
local function fitting(b,s)
    local x = s*5.96
    b:wall(x,1.51,-9.16,4.08,3.02,0.14,sage)
    for t=-1,1,2 do b:wall(s*3.92,1.51,-10.9+t*1.25,0.14,3.02,0.94,sage) end
    b:wall(s*3.92,2.735,-10.9,0.14,0.57,1.56,sage)
    b:door(s<0 and 4 or 5,s*3.92,-10.9,1.56,-s*90,"privacy")
    b:prop("mode_haus_spiegel",x,-12.46,0,0.11)
    b:prop("mode_haus_haken",s*7.87,-11.72,-s*90,1.52)
    b:prop("mode_haus_bank",s*7.37,-10.72,-s*90)
    b:prop("mode_haus_matte",x,-10.93)
    b:prop("zweitfaden_stoffbilder",x,-8.82,0,1.24)
    b:box(x,3.04,-10.9,4.08,0.12,3.49,sage)
    b:box(x,2.93,-10.9,1.9,0.12,0.18,0x01fff2dc)
    b:light(x,2.63,-10.9,3.4,0xffefe3,0.94)
end

function Bridal.fit(b)
    Shop.front(b,"Vellum Bridal",ivory,true)
    for s=-1,1,2 do
        fitting(b,s)
        b:wall(s*4.68,0.226,-1.13,4.88,0.452,1.68,sage)
        b:box(s*4.68,0.464,-1.13,4.93,0.036,1.74,ivory)
        b:prop("krankenhaus_gruenpflanze",s*6.58,-1.11,0,0.49)
    end
    b:prop("mode_salon_seide_staender_kleider_en",-7.23,-4.01,90)
    b:prop("mode_salon_havn_staender_anzug_en",-7.23,-6.8,90)
    b:prop("mode_salon_havn_puppe_links",3.42,-1.18,9,0.49)
    b:prop("mode_salon_havn_puppe_rechts",5.09,-1.21,-12,0.49)
    b:prop("eigenheim_samtsofa",6.93,-5.22,-90)
    b:prop("friseur_couchtisch",5.19,-5.22)
    b:prop("zweitfaden_stapel",5.19,-5.22,-18,0.49)
    b:prop("zweitfaden_tisch",-3.49,-5.86)
    b:prop("zweitfaden_naehmaschine",-3.27,-5.9,0,0.84)
    b:prop("zweitfaden_stapel",-4.24,-5.94,11,0.84)
    b:prop("polizei_drehstuhl",-3.3,-6.95)
    b:prop("mode_haus_muster_en",0,-17.85,0,1.54)
    b:box(0,0.011,-6.42,3.19,0.022,10.8,M.wear+0x9cae98)
end

-- Cut the skirt in overlapping flutes around a cinched waist and an off-the-shoulder bodice.
local function gown(k,cloth,sash)
    k:post(0,0,0,0.19,1.71,brass,0.038)
    k:post(0,0.064,0,0.66,1.02,cloth,0.128,20)
    for i=1,16 do
        local a = i*math.pi/8
        local x,z = math.cos(a),math.sin(a)
        k:tube(x*0.58,0.073,z*0.58,x*0.118,1.03,z*0.118,0.119,0.026,10,cloth)
    end
    k:post(0,1.028,0,0.128,0.344,cloth,0.197,12)
    k:post(0,1.023,0,0.147,0.079,sash,0.15,12)
    k:oval(0,1.42,0,0.265,0.086,0.155,12,0xd3b296)
    for s=-1,1,2 do
        k:rod(s*0.07,1.315,0.084,s*0.287,1.43,0,0.083,cloth,8)
        k:rod(s*0.29,1.43,0,s*0.36,1.26,0.04,0.078,cloth,8)
    end
    k:loop(0,1.03,0.166,0.12,0.063,0.021,sash,true)
    k:ball(0,1.714,0,0.061,brass)
end

function Bridal.draw(k)
    k:cord(0.055,ivory,{-3.19,3.76,0.31,-2.91,3.32,0.31,-2.62,3.76,0.31,-2.9,3.55,0.31,-3.19,3.76,0.31})
    gown(k:at(-5.3,0.49,-1.12,-10),ivory,brass)
    gown(k:at(-3.39,0.49,-1.12,14),0xe6b8ae,ivory)
    for i=-1,1 do Shop.pendant(k,0,-6+i*3,3.19,brass) end
    for s=-1,1,2 do
        for i=-7,7 do k:post(s*5.96+i*0.23,0.13,-9.03,0.13,2.69,0xb59583) end
        k:box(s*5.96,2.87,-9.03,3.79,0.084,0.35,brass)
    end
end

return Bridal
