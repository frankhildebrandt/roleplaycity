local M = require("games.linden.scenery.materials")
local Plan = require("games.linden.klint.hotels.plan")
local cabin = require("games.linden.klint.hotels.cabin")
local Trim = require("games.linden.klint.hotels.trim")
local Details = require("games.linden.klint.hotels.details")
local Features = require("games.linden.klint.hotels.features")
local stone = 0xcdc4b2
local bronze,glass = M.lacquer+0xb99969,M.pane+0xe1e7e6

local art = {{"werft","pylon"},{"regen","nacht"},{"kupfer","beton"}}
local views = {{"viadukt","gezeiten","reede"},{"gezeiten","horizont","viadukt"},{"horizont","reede","gezeiten"}}

local function reception(b)
    local s = b.site
    b:wall(0,0.51,1.8,7.28,1,1,s.tint)
    b:box(0,1.047,1.8,7.46,0.092,1.14,stone)
    b:box(0,0.15,1.285,7.26,0.05,0.04,s.trim)
    for i=-17,17 do b:box(i*0.2,0.598,1.28,0.055,0.771,0.067,M.planks+s.wood) end
    b:part(Details.deskBack,0,0,2.3,0,s.decor.raised)
    b:prop("motel_gaestebuch",0,1.6,180,1.093)
    b:prop("motel_glocke",-0.52,1.58,0,1.093)
    b:prop("motel_schluesselbrett",0,4.87,180,1.67)
    for side=-1,1,2 do
        b:prop("polizei_drehstuhl",side*1.95,2.97,180)
        b:prop("klint_wohn_tischlampe",side*3.1,1.8,180,1.093)
        b:prop("motel_kuebel",side*5.25,4.22)
        b:prop("motel_strandrose",side*5.25,4.22,0,0.455)
        b:prop("klint_bild_"..art[s.index][side<0 and 1 or 2],side*3.37,4.85,180,1.18)
        for i=0,3 do
            b:box(side*(4.84+i*0.26),1.98,4.86,0.087,3.91,0.094,s.trim)
        end
        b:prop("motel_pendelleuchte",side*1.9,1.81,0,b.h)
        b:box(side*1.93,1.4,1.92,0.84,0.48,0.084,0x243035)
        b:box(side*1.93,1.23,1.92,0.1,0.3,0.1,bronze)
        b:box(side*1.93,1.4,1.968,0.79,0.433,0.018,0x016e9ca4)
        b:light(side*2.15,2.96,2,6.6,1.04)
    end
end

local function backRooms(b)
    local h,s = b.h,b.site
    local ivory = s.decor.wall
    local depth = s.d/2-5
    b:wall(0,h/2,5,12,h,0.2,M.planks+s.wood)
    b:solid(0,h/2,5+depth/2,12,h,depth)
    for side=-1,1,2 do
        local x = 9*side
        b:opening(x,5,6,1.21,side<0 and "privacy" or "crown",ivory)
        b:wall(side*6,h/2,8,0.18,h,6,ivory)
        b:wall(side*12,h/2,8,0.18,h,6,ivory)
        b:wall(x,h/2,11,6,h,0.2,ivory)
        local inner,outer = 12.09,s.w/2-0.24
        b:solid(side*(s.w/2+12)/2,h/2,5+depth/2,s.w/2-12,h,depth)
        b:box(side*(inner+outer)/2,h/2,5.1,outer-inner,h,0.2,ivory)
        b:solid(x,h/2,11+(depth-6)/2,6,h,depth-6)
        for _,span in ipairs({{6.1,8.3},{9.7,12.1}}) do
            Trim.wall(b,false,4.9,math.min(side*span[1],side*span[2]),math.max(side*span[1],side*span[2]),-1,true)
        end
        Trim.crown(b,false,4.9,math.min(side*6.1,side*12.1),math.max(side*6.1,side*12.1),-1)
        Trim.wall(b,false,5,math.min(side*inner,side*outer),math.max(side*inner,side*outer),-1,true)
        b:box(x,2.72,4.87,1.74,0.43,0.075,s.tint)
        b:prop("moewenhof_leuchte",x,8,0,h)
        b:light(x,3.37,8,6.3,1.38)
    end
    b:box(-9,0.023,8,5.81,0.011,5.83,M.concrete+0xbac7c7)
    b:prop("polizei_wc",-10.72,10.45,180,0.03)
    b:prop("polizei_papierhalter",-11.88,10.03,90,0.73)
    b:prop("motel_waschtisch",-6.38,7.38,-90,0.03)
    b:prop("motel_spiegel",-6.14,7.38,-90,1.62)
    b:prop("motel_handtuchhalter",-6.14,8.35,-90,1.41)
    b:wall(-9.45,1.13,9.43,0.14,2.22,2.86,s.tint)
    b:prop("polizei_schreibtisch",9,8.57,180)
    b:prop("polizei_drehstuhl",9,9.58,180)
    b:prop("polizei_schreibtischlampe",8.31,8.58,38,0.765)
    b:prop("moewenhof_seekarte",9.25,8.55,-8,0.767)
    b:prop("klint_wohn_sessel",9.31,7.38,12)
    b:prop("moewenhof_regal",6.34,9.77,90)
    b:prop("moewenhof_regal",6.34,8.58,90)
    b:prop("moewenhof_kommode",11.62,8.72,-90)
    b:prop("moewenhof_druck",9,10.89,180,1.36)
    b:prop("wanduhr",6.12,7.23,90,2.1)
    b:prop("motel_becher",9.68,8.35,0,0.77)
    b:prop("motel_krug",11.62,9.12,0,0.77)
    b:prop("motel_strauss",11.62,9.12,0,1.022)
end

local function lounge(b,rug)
    local s,x,z = b.site,rug.x,rug.z
    b:box(x,0.024,z,rug.w,0.015,rug.d,s.tint)
    b:box(x,0.034,z,5.66,0.009,5.07,s.trim)
    b:box(x,rug.top-0.0045,z,5.53,0.009,4.94,s.tint)
    b:prop(s.index==1 and "motel_bank" or "moewenhof_sofa",x,z-1.74,0,0.046)
    for side=-1,1,2 do
        b:prop("klint_wohn_sessel",x+side*1.18,z+1.48,-side*151,0.046)
        b:prop("motel_pendelleuchte",x+side*1.26,z,0,b.h)
    end
    b:prop("klint_wohn_beistelltisch",x,z,0,0.046)
    b:prop("motel_krug",x,z,0,0.603)
    b:prop("motel_strauss",x,z,0,0.855)
    b:prop("moewenhof_stehlampe",x-2.24,z-1.85,0,0.046)
    b:light(x,3.12,z,7.9,1.12)
end

return function(s)
    local b = Plan.new(s,3.94)
    local h,w,d = b.h,s.w,s.d
    local floor,ivory = 0.017,s.decor.wall
    b:wall(0,floor-0.081,0,w,0.162,d,s.decor.floor)
    b:part(Trim.tiles,0,floor+0.002,0,0,{decor=s.decor,w=w-0.8,d=d-0.8})
    Trim.coffers(b,w-0.5,d-0.5)
    b:wall(0,h+0.09,0,w,0.18,d,ivory)
    b:solid(0,h/2,d/2-0.12,w,h,0.24)
    b:box(0,(floor+h)/2,d/2-0.12,w-0.48,h-floor,0.24,s.face)
    b:opening(0,-d/2+0.1,5.8,2.44,"entry",s.tint)
    for side=-1,1,2 do
        b:solid(side*(w/2-0.12),h/2,0,0.24,h,d)
        b:box(side*(w/2-0.12),(floor+h)/2,0,0.24,h-floor,d,ivory)
        local span,x = w/2-2.9,side*(w/2+2.9)/2
        b:solid(x,h/2,-d/2+0.1,span,h,0.2)
        b:box(x,1.87,-d/2+0.1,span,3.22,0.032,glass)
        b:box(x,0.23,-d/2+0.12,span,0.46,0.29,s.tint)
        b:box(x,3.52,-d/2+0.12,span,0.84,0.29,s.tint)
        for i=0,5 do b:box(side*(2.9+span*i/5),1.81,-d/2+0.1,0.13,3.36,0.26,bronze) end
        b:box(side*2.33,0.033,-7.3,0.043,0.01,12.61,s.trim)
        b:prop("motel_kuebel",side*2.84,-d/2+1.09)
        b:prop("motel_strandrose",side*2.84,-d/2+1.09,0,0.455)
        b:light(side*9.32,3.43,0.53,7.8,1.26)
        b:prop("klint_bild_"..views[s.index][side<0 and 1 or 2],side*(w/2-0.28),-7.72,-side*90,1.45)
        Trim.wall(b,true,side*(w/2-0.24),-d/2+0.3,5,-side,true)
        Trim.crown(b,true,side*(w/2-0.24),-d/2+0.3,5,-side)
        if s.index>1 then
            for _,z in ipairs({-4.92,-12.1}) do
                local x = side*5.57
                b:solid(x,h/2,z,0.68,h,0.68)
                b:box(x,h/2,z,0.68,h-0.72,0.68,M.planks+s.wood)
                for _,y in ipairs({0.18,h-0.18}) do
                    b:box(x,y,z,0.78,0.36,0.78,s.tint)
                    b:box(x,y,z,0.8,0.068,0.8,s.trim)
                end
                b:box(x-side*0.38,1.89,z,0.106,0.94,0.14,0x01ffe3b4)
            end
        end
    end
    for _,rug in ipairs(s.rugs) do lounge(b,rug) end
    b:box(0,0.024,-7.3,4.96,0.01,12.66,s.tint)
    b:prop("moewenhof_sofa",w/2-0.78,0,-90)
    b:prop("klint_bild_"..views[s.index][3],w/2-0.28,0,-90,1.5)
    Features.build(b,9.2,-2.6)
    b:part(Details.luggage,-7.4,0.02,-3.2,24,s.tint)
    b:solid(-7.4,0.9,-3.2,1.1,1.8,0.9)
    b:prop("autohaus_prospektstaender",-5.3,4.66,180)
    b:light(0,3.11,-d/2,7.4,1.31)
    for i=1,3 do
        b:box(0,3.88,-i*3.66,3.89,0.12,0.6,s.tint)
        b:box(0,3.81,-i*3.66,3.74,0.04,0.48,0x01ffebc9)
        b:light(0,3.53,-i*3.66,6.55,0.86)
    end
    cabin(b)
    reception(b)
    backRooms(b)
    return b
end
