local Beach = require("games.linden.scenery.traces.models.beach")
local Posters = require("games.linden.scenery.traces.models.posters")
local Paint = require("games.linden.scenery.traces.paint")
local Cloth = require("games.linden.places.summer.cloth")
local C = require("games.linden.scenery.traces.palette")
local aqua, deep, foam, melon = 0x1e9292, 0x15495b, 0xfff0ce, 0xf26a40

-- The leading edge follows a breaking wave. Carry the entire outline into the far tile.
local function roof(k)
    local points = {{-4.52,4.59}, {-3.29,3.98}, {-1.95,3.57}, {-0.33,3.44}, {1.56,3.58}, {3,3.94}, {4.43,4.72}}
    for i = 2, #points do
        local x,y = unpack(points[i-1])
        local u,v = unpack(points[i])
        local tint = i%2 == 0 and aqua or 0x237687
        for s = -1, 1, 2 do
            local z = s*2.636
            Cloth.triangle(k,x,y,z, u,v,z, u,v-0.18,z,foam)
            Cloth.triangle(k,x,y,z, u,v-0.18,z, x,y-0.18,z,foam)
        end
        k:tri(x,y-0.18,-2.636, u,v-0.18,-2.636, u,v-0.18,2.636,C.pine)
        k:tri(x,y-0.18,-2.636, u,v-0.18,2.636, x,y-0.18,2.636,C.pine)
        k:tri(x,y,2.636, u,v,2.636, u,v,-2.636,tint)
        k:tri(x,y,2.636, u,v,-2.636, x,y,-2.636,tint)
        if k.detail < 2 then k:rod(x,y-0.132,2.67, u,v-0.132,2.67, 0.063,melon) end
    end
    for _, p in ipairs({points[1],points[#points]}) do
        k:box(p[1],p[2]-0.09,0, 0.039,0.181,5.276,foam)
    end
end

local function school(k)
    k:box(0,-0.04,0, 8.29,0.139,4.86,C.pine)
    k:box(0,1.45,-1.985, 6.94,2.96,0.15,aqua)
    k:box(-1.346,0.478,1.75, 4.239,1.05,0.635,deep)
    k:box(-1.346,1.047,1.75, 4.239,0.104,0.804,C.pine)
    for side = -1, 1, 2 do
        for s = -1, 1, 2 do
            k:box(side*3.59,2.025,1.916*s, 0.225,4.103,0.226,C.wood)
        end
        k:box(side*3.59,0.499,0, 0.167,1.1,3.6,aqua)
        k:box(side*3.59,1.066,0, 0.222,0.076,3.61,foam)
        k:box(side*3.59,3.02,0, 0.24,0.18,4.54,C.pine)
    end
    k:box(0,2.932,1.968, 7.37,0.717,0.227,deep)
    roof(k)
    if k.detail == 2 then return end
    k:box(0,2.529,1.89, 3.9,0.062,0.086,0x18ffe1ad)
    for s = -1, 1, 2 do
        k:box(0,2.926+s*0.298,2.086, 7.31,0.041,0.034,melon)
        k:rod(s*3.54,2.996,2.057, s*2.43,3.567,2.45, 0.084,C.wood)
        k:box(s*2.64,1.84,-1.886, 1.18,1.51,0.067,foam)
        k:box(s*2.64,1.84,-1.84, 1.034,1.347,0.05,deep)
        k:box(s*2.64,1.84,-1.797, 0.077,1.35,0.057,foam)
    end
    k:box(0,1.575,-1.877, 3.028,1.851,0.081,C.oak)
    k:box(0,1.575,-1.816, 2.854,1.667,0.068,0x22423e)
    if k.detail > 0 then return end
    for i = -2, 2 do
        Paint.face(k,-0.566,1.491+i*0.246,-1.77, 1.105,0.035,foam)
        Paint.face(k,0.356,1.491+i*0.246,-1.77, 0.385,0.035,C.yellow)
    end
    Posters.regattaplakat(k:at(0.984,1.24,-1.778))
    Beach.strandkorbdecke(k:at(-2.893,1.099,1.727))
    Beach.sonnenmilch(k:at(-1.242,1.099,1.855))
    Beach.schnorchel(k:at(0.07,1.099,1.878))
    for i = 0, 13 do
        k:box(-3.397+i*0.315,0.498,2.075, 0.05,0.98,0.041,aqua)
    end
end

local function lockers(k)
    k:box(0,1.042,0, 3.11,2.111,0.63,deep)
    k:box(0,2.126,0, 3.225,0.106,0.768,foam)
    k:box(0,2.425,0, 2.03,0.495,0.176,deep)
    for i = 1, 5 do
        local x = (i-3)*0.61
        k:box(x,1.057,0.318, 0.574,1.918,0.059,i%2 == 1 and aqua or C.blue)
        if k.detail < 2 then
            k:box(x+0.195,1.031,0.374, 0.045,0.17,0.054,C.cream)
            Paint.face(k,x,1.577,0.35, 0.286,0.099,foam)
            if k.detail == 0 then
                for j = 1, 3 do Paint.face(k,x,1.685+j*0.066,0.354, 0.331,0.027,deep) end
                for j = 1, i do Paint.face(k,x+(j-(i+1)/2)*0.036,1.575,0.353, 0.022,0.057,deep) end
            end
        end
    end
end

local function vane(k)
    k:post(0,-0.06,0, 0.133,6.863,C.wood,0.079,6)
    k:rod(-1.285,6.51,0, 1.367,6.51,0, 0.071,deep)
    Cloth.triangle(k,1.121,6.176,0, 1.815,6.51,0, 1.121,6.844,0,melon)
    Cloth.triangle(k,-1.597,6.926,0, -0.696,6.809,0, -1.23,6.51,0,melon)
    Cloth.triangle(k,-1.23,6.51,0, -0.696,6.809,0, -0.696,6.211,0,melon)
    Cloth.triangle(k,-1.23,6.51,0, -0.696,6.211,0, -1.597,6.094,0,melon)
    k:ball(0,6.859,0,0.143,C.yellow)
    for i = 1, 5 do
        local x = 0.29-(i-1)*0.491
        k:tube(x,5.808+x*0.153,0, x-0.491,5.808+(x-0.491)*0.153,0,
               0.334-0.042*i,0.292-0.042*i,8,i%2 == 0 and foam or melon)
    end
    if k.detail == 2 then return end
    k:post(0,0,0, 0.294,0.614,deep,0.217)
    k:rod(0,5.208,-0.878, 0,5.208,0.878, 0.044,deep)
    k:rod(-0.818,5.208,0, 0.818,5.208,0, 0.044,deep)
    k:ball(0,5.208,-0.878,0.112,melon)
end

return {
    models = {
        summer_school = {
            parts = {{6.94,0.15,2.93, z=-1.985}, {4.24,0.81,1.11, x=-1.346,z=1.75},
                {0.24,4.07,4.08, x=-3.59}, {0.24,4.07,4.08, x=3.59}},
            draw = school, sign = {2.931,2.118,0.517}, light = {2.432,1.43,6.3},
        },
        summer_boards = {3.27,0.66,2.93, draw = require("games.linden.places.summer.bretter"),
            light = {0.48,0.855,4.23}},
        summer_lockers = {3.11,0.775,2.67, draw = lockers, sign = {2.425,0.12,0.27}},
        summer_vane = {0.57,0.57,6.94, draw = vane},
    },
    place = function(put)
        put("summer_school",0,-9.6,0,"KAMMWIND")
        put("summer_boards",-5.86,-6.8)
        put("summer_vane",-4.42,-9.97)
        put("summer_lockers",5.86,-8,0,"SPINDE")
        put("bench",5.91,-4.71)
        put("chalk",-2.84,-4.04,0,"KURSE")
        put("lantern",8.13,-6.48)
    end,
}
