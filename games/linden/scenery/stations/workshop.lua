local B = require("games.linden.scenery.stations.brand")
local Paint = require("games.linden.scenery.traces.paint")
local Workshop = {}

-- A portable air hose, an analogue dial and a second reel for rinsing the windscreen.
local function air(k, x, color, side)
    k:box(x,1.05,0, 0.969,2.1,0.683,B.deep)
    k:box(x,1.914,0, 1.046,0.409,0.742,color)
    k:box(x,2.139,0, 1.06,0.055,0.756,B.pearl)
    if k.detail > 1 then return end
    local back = k:at(x,0,0,180)
    Paint.face(back,0,0.89,0.349,0.832,1.487,B.metal)
    Paint.face(back,0,1.37,0.355,0.693,0.356,B.ink)
    B.mark(back,0,1.37,0.363,0.264)
    for i = 0, 3 do Paint.face(back,0,0.31+i*0.082,0.355,0.645,0.041,B.ink) end
    back:box(0.266,0.931,0.363, 0.048,0.251,0.049,B.black)
    k:tube(x,1.41,0.317, x,1.41,0.4, 0.213,0.21,16,B.black)
    k:tube(x,1.41,0.4, x,1.41,0.417, 0.18,0.18,16,B.pearl)
    Paint.face(k,x+0.042,1.462,0.423, 0.021,0.168,B.black,-39)
    k:tube(x,0.647,0.337, x,0.647,0.475, 0.374,0.374,16,color)
    if k.detail > 0 then return end
    for i = 0, 2 do k:loop(x,0.647,0.483, 0.215+i*0.058,0.215+i*0.058,0.025,B.ink,true,16) end
    k:cord(0.028,B.black,{
        x+0.31*side,0.591,0.489, x+0.418*side,0.361,0.447, x+0.627*side,0.474,0.422,
        x+0.717*side,0.842,0.319, x+0.663*side,1.422,0.283,
    })
    k:rod(x+0.663*side,1.411,0.287, x+0.542*side,1.57,0.072, 0.064, color,6)
end

function Workshop.service(frame)
    local k = frame:at(0,0,0,90)
    air(k,-0.97,B.service,-1)
    air(k,0.97,B.teal,1)
    k:box(0,0.58,0, 0.794,1.16,0.581,B.metal)
    if k.detail > 1 then return end
    k:box(0,1.13,0, 0.823,0.073,0.614,B.ink)
    k:box(0,0.912,0.299, 0.522,0.129,0.044,B.black)
    k:box(0.053,0.845,0.325, 0.258,0.133,0.017,B.ice,7)
end

function Workshop.tyres(k)
    k:box(0,0.08,0, 0.815,0.155,2.635,B.deep)
    for i = -1, 1 do
        local count = i == 0 and 5 or 3-i
        for j = 1, count do
            local y, z = 0.155+(j-1)*0.262, i*0.837
            k:post(0,y,z, 0.376,0.258,0x243034,0.376,k.detail == 0 and 14 or 8)
            if k.detail == 0 then
                k:post(0,y+0.024,z, 0.39,0.212,0x1c2429,0.39,14)
                k:post(0,y+0.254,z, 0.232,0.008,0x10191b,0.232,14)
            end
        end
    end
end

local function shutter(k)
    k:box(0,1.694,0, 4.12,3.407,0.073,B.metal)
    k:box(0,2.557,0.04, 3.96,0.535,0.053,B.ink)
    for i = -2, 2 do
        k:box(i*0.765,2.557,0.073, 0.69,0.412,0.033,0x16b8c5ac)
    end
    if k.detail > 0 then return end
    for i = 1, 16 do
        if i < 12 or i > 14 then k:box(0,i*0.201,0.04, 4.104,0.021,0.022,0x455b60) end
    end
    k:box(0,0.313,0.055, 0.535,0.071,0.047,B.black)
end

-- A closed service store, with the working equipment outside in the drive-through lane.
function Workshop.workshop(frame, p)
    local k = frame:at(0,0,0,-90)
    k:box(0,p.h/2-0.09,0, p.d,p.h+0.18,p.w,B.deep)
    k:box(0,3.93,0, p.d+0.04,0.945,p.w+0.057,B.ink)
    k:box(0,3.48,0, p.d+0.06,0.091,p.w+0.08,B.service)
    if k.detail > 1 then return end
    shutter(k:at(-1.087,0,2.399))
    k:box(3.564,1.927,2.41, 4.214,2.183,0.059,B.ink)
    for i = -1, 1 do
        k:box(3.564+i*1.345,1.927,2.445, 1.247,1.961,0.038,0x1695bba8)
        k:box(3.564+i*1.345,2.366,2.476, 1.247,0.068,0.042,B.deep)
    end
    for i = 0, 8 do k:box(-5.914+i*0.272,1.747,2.402, 0.193,3.32,0.091,B.wood) end
    for sign = -1, 1, 2 do
        k:box(sign*6.124,1.714,2.365, 0.159,3.446,0.229,B.teal)
        k:box(sign*1.426,3.958,2.44, 0.09,0.664,0.063,B.service)
    end
end

function Workshop.label(sign)
    sign("LUFT", 9.39, 2.077, 0.97, 0.204, 90, B.ice)
    sign("WASSER", 9.39, 2.077, -0.97, 0.19, 90, B.ice)
    sign("REIFEN", 14.932, 3.946, -3.706, 0.526, -90, B.ice)
    sign("24 / 7", 14.932, 3.946, 0, 0.55, -90, B.fuel)
    sign("WERKSTATT", 14.932, 3.946, 3.751, 0.516, -90, B.ice)
end

return Workshop
