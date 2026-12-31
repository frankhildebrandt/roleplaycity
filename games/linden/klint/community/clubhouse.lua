local Vehicles = require("games.linden.klint.motors.vehicles")
local M = require("games.linden.scenery.materials")
local Clubhouse = {}
local iron,steel,oak = M.iron+0x2b3033,M.iron+0x8f979a,M.planks+0x5a3d2b
local motorbike = 15

-- A closed street front: brick piers, a roller gate for the machines and one narrow window at the bar.
local function front(b)
    local half,club = b.half,b.design
    local width = half-1.3
    b:box(0,3.5,0,2*half,1,0.4,club.trim)
    b:box(0,2.96,0.12,2*half,0.06,0.3,club.ink)
    b:box(0,2.76,0,2.6,0.42,0.11,club.trim)
    b:sign(club.name,0,3.5,0.22,0.5,0,club.ink)
    for s=-1,1,2 do b:box(s*(half+1.3)/2,1.47,-0.05,width,2.94,0.24,club.skin) end
    b:box(-(half+1.3)/2,1.38,0.09,4.3,2.7,0.05,steel)
    for i=0,16 do b:box(-(half+1.3)/2,0.1+i*0.16,0.125,4.3,0.03,0.03,iron) end
    for s=-1,1,2 do b:box(-(half+1.3)/2+s*2.2,1.4,0.1,0.14,2.8,0.16,iron) end
    local x = (half+1.3)/2
    b:box(x,1.95,0.09,3.6,0.92,0.05,M.glass+0x3a2f2c)
    b:box(x,1.44,0.12,3.8,0.09,0.2,iron)
    for i=-4,4 do b:box(x+i*0.4,1.95,0.14,0.04,0.96,0.04,iron) end
    b:light(0,2.6,1.1,4.4,club.glow,1.5)
end

local function bar(b)
    for i=0,1 do
        b:prop("kneipe_tresen",4+i*1.8,-5.4)
        b:prop("kneipe_regal",4+i*1.8,-7.35)
    end
    for i=0,2 do b:prop("kneipe_barhocker",3.6+i*1.25,-4.45,180) end
    b:prop("kneipe_zapfanlage",4.9,-5.56,0,1.056)
    b:prop("kneipe_wasserglas",4.1,-5.5,0,1.056)
    b:prop("kneipe_sanddorn",6.1,-5.6,0,1.056)
    b:prop("kneipe_fasstisch",5.6,-1.9)
    for s=-1,1,2 do b:prop("kneipe_barhocker",5.6+s*0.91,-1.9,-s*90) end
    b:wall(5,1.95,-7.86,4.9,3.9,0.16,b.design.trim)
end

-- The members meet at a long table with the club's sign carved into it.
local function chapel(b)
    b:solid(4.9,0.38,-12.2,1.5,0.76,4.4)
    for i=-1,1 do
        for s=-1,1,2 do b:prop("bugholzstuhl",4.9+s*1.15,-12.2+i*1.3,-s*90) end
    end
    b:prop("bugholzstuhl",4.9,-14.9,0)
    b:prop("polizei_becher",4.6,-11.4,0,0.77)
    b:prop("polizei_becher",5.3,-12.7,40,0.77)
end

local function garage(b)
    for i,paint in ipairs(b.design.paints) do
        local z = -1.4-i*1.35
        b:solid(-5.7,0.62,z,2.1,1.24,0.8)
        b.bikes[i] = {z=z,paint=paint}
    end
    b:prop("ganghof_werkbank",-6.8,-8.6,90)
    b:prop("asphalt_werkzeugwagen",-4.3,-7.7,14)
    b:prop("story_reifen",-6.3,-11.5)
    b:solid(-4.5,0.42,-13.4,1.5,0.84,2.7)
    b:prop("kneipe_dartscheibe",-7.38,-13.4,90,1.74)
    b:prop("moewenhof_sofa",-6.2,-15.9,0)
end

function Clubhouse.fit(b)
    b.bikes = {}
    front(b)
    bar(b)
    chapel(b)
    garage(b)
    local glow = b.design.glow
    for _,p in ipairs({{-4.6,-3.8},{4.8,-3.2},{-4.6,-9.8},{4.9,-12.2},{-4.6,-13.6},{0,-8}}) do
        b:box(p[1],3.9,p[2],1.5,0.08,0.24,0x01ffe2b8)
        b:light(p[1],3.3,p[2],6,0xffd9a6,0.95)
    end
    b:light(4.9,1.9,-7.3,4,glow,2)
    b:light(0,2.2,1.4-b.depth,4,glow,2.4)
end

local function billiards(k,cloth)
    k:bevel(0,0.7,0,1.5,0.2,2.7,oak,0.03)
    k:box(0,0.806,0,1.22,0.016,2.42,M.wear+cloth)
    for s=-1,1,2 do
        k:bevel(s*0.68,0.83,0,0.14,0.07,2.7,oak,0.02)
        k:bevel(0,0.83,s*1.28,1.5,0.07,0.14,oak,0.02)
        for t=-1,1,2 do k:post(s*0.6,0,t*1.15,0.075,0.62,oak,0.095,8) end
    end
    if k.detail>0 then return end
    local shades = {0xf5d547,0x2d57a8,0xb63030,0x5a3480,0xe07a2c,0x2f7a4c,0x7b2430,0x20222a}
    for i,shade in ipairs(shades) do
        k:ball(-0.36+(i*5%8)*0.1,0.843,-0.9+(i*3%7)*0.27,0.029,shade)
    end
    k:rod(-0.5,0.85,1.1,0.1,0.85,-0.3,0.011,0xd9b98a,6)
end

local function council(k,club)
    k:bevel(0,0.72,0,1.5,0.08,4.4,oak,0.02)
    for s=-1,1,2 do k:box(0,0.34,s*1.6,0.9,0.68,0.12,oak) end
    k:loop(0,0.764,0,0.5,0.5,0.012,club.ink,false,28)
end

-- The badge hangs on the gate, over the bar and on the rear wall of the passage. The name appears once.
function Clubhouse.draw(k,b)
    local club = b.design
    club.badge(k:at(-(b.half+1.3)/2,1.5,0.15),1.05)
    club.badge(k:at(4.9,3.38,-7.76),0.46)
    club.badge(k:at(0,2.35,0.12-b.depth),1.1)
    for i,bike in ipairs(b.bikes) do Vehicles.show(k,-5.7,bike.z,78+i*4,motorbike,bike.paint) end
    billiards(k:at(-4.5,0,-13.4),club.cloth)
    council(k:at(4.9,0,-12.2),club)
    for s=-1,1,2 do
        k:box(s*7.39,2,-8.3,0.03,3.7,16.4,club.wall)
        k:box(s*7.36,1.1,-8.3,0.05,0.08,16.4,club.ink)
        k:box(s*7.37,0.55,-8.3,0.05,1.06,16.4,oak)
    end
    for i=1,5 do k:box(0,3.86,-i*2.9,2*b.half-0.2,0.2,0.18,oak) end
end

return Clubhouse
