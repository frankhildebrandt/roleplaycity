local C = require("games.linden.scenery.traces.palette")
local Posters = require("games.linden.scenery.traces.models.posters")
local Paint = require("games.linden.scenery.traces.paint")
local Street = {}
local iron, stripe = 0x234444, 0xcb975e
local bills = {
    Posters.fischwoche, Posters.sonnenangebot, Posters.kinobogen, Posters.flohmarkt,
    Posters.regattaplakat, Posters.fahrplanrest, Posters.tapetenwechsel, Posters.abrisszettel,
}

-- Eight panels carry the local programme, with odd scraps still visible around the edges.
function Street.pillar(k, item)
    k:post(0,-0.1,0, 0.928,0.44,C.stone,0.887,8)
    k:post(0,0.32,0, 0.831,2.569,iron,0.831,8)
    k:post(0,2.86,0, 0.932,0.286,iron,0.972,8)
    k:post(0,3.126,0, 1.066,0.716,0x45736a,0.178,8)
    if k.detail > 1 then return end
    k:post(0,3.119,0, 1.071,0.082,stripe,1.091,8)
    k:post(0,0.37,0, 0.891,0.094,stripe,0.865,8)
    k:ball(0,3.881,0, 0.152,stripe)
    for i = 1, 8 do
        local face = k:at(0,0,0,i*45)
        face:box(0,1.674,0.821, 0.694,2.331,0.104,i%3 == 2 and 0xd1ab7d or C.paper)
        local a = (item.seed+i)%#bills+1
        if k.detail == 0 then
            bills[a](face:at(0,1.761,0.874))
            bills[(a+2)%#bills+1](face:at(0,0.821,0.874))
            if i%2 == 0 then Posters.druckreste(face:at(-0.02,0.568,0.889)) end
        else
            Paint.face(face,0,2.157,0.88, 0.51,0.678,i%2 == 1 and C.red or C.teal)
            Paint.face(face,0,1.162,0.88, 0.47,0.511,C.navy)
        end
    end
end

function Street.bin(k, item)
    local metal = item.seed%3 == 0 and iron or 0xc95032
    k:post(0,-0.08,-0.176, 0.097,1.046,C.iron,0.082,5)
    k:post(0,0.151,0, 0.232,0.566,metal,0.273,8)
    k:post(0,0.698,0, 0.28,0.075,C.coal,0.278,8)
    k:post(0,0.924,0, 0.312,0.11,metal,0.23,8)
    if k.detail > 0 then return end
    k:post(0,1.029,0, 0.107,0.012,C.iron)
    k:post(0,0.757,0, 0.231,0.021,0x1d2121)
    for s = -1, 1, 2 do
        k:box(s*0.244,0.844,0, 0.062,0.241,0.097,C.iron)
        k:box(0,0.523,s*0.248, 0.118,0.153,0.036,C.cream)
        k:box(0,0.527,s*0.269, 0.053,0.084,0.014,C.iron)
    end
end

-- Pavement menus advertise a special and two smaller items on a painted slate.
function Street.chalk(k, item)
    local timber = item.seed%2 == 1 and C.oak or C.wood
    k:bevel(0,0.719,0.143, 0.791,1.085,0.091,timber,0.019)
    for s = -1, 1, 2 do
        k:bevel(s*0.365,0.615,0.164, 0.079,1.398,0.098,timber,0.011)
        k:rod(s*0.334,1.232,0.101, s*0.334,-0.039,-0.293, 0.054,timber)
    end
    k:box(0,0.727,0.192, 0.677,0.976,0.033,0x243b35)
    if k.detail > 0 then return end
    Paint.face(k,0,0.96,0.211, 0.519,0.017,C.yellow)
    for i = 1, 3 do
        local y = 1.033-i*0.199
        local w = 0.242+(i*3+item.seed)%5*0.037
        Paint.face(k,w/2-0.263,y,0.211, w,0.036,C.paper,3)
        Paint.face(k,-0.139,y-0.068,0.211, 0.208,0.022,C.tin,4)
        Paint.face(k,0.196,y,0.211, 0.101,0.038,i%2 == 0 and C.mint or C.ochre,8)
    end
end

function Street.guide(k)
    k:post(0,-0.089,0, 0.142,0.424,iron,0.117,7)
    k:post(0,0.294,0, 0.076,2.978,iron,0.054,6)
    k:bevel(0,2.78,0, 2.267,0.534,0.152,iron,0.028)
    if k.detail > 1 then return end
    k:ball(0,3.326,0, 0.124,stripe)
    for s = -1, 1, 2 do
        k:box(0,2.78+s*0.214,0.075, 2.203,0.023,0.019,stripe)
        k:box(s*1.072,2.78,0.075, 0.023,0.447,0.019,stripe)
    end
end

return Street
