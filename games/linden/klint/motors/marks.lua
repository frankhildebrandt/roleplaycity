local Paint = require("games.linden.scenery.traces.paint")
local marks = {}

function marks.tires(k,ink)
    k:loop(0,0,0,0.55,0.55,0.12,ink,true,16)
    for i=-1,1 do Paint.face(k,0,i*0.21,0,0.37,0.106,ink,-24) end
end

function marks.salvage(k,ink)
    for s=-1,1,2 do
        k:box(s*0.42,0.09,0,0.28,0.91,0.046,ink)
        k:box(s*0.42,0.55,0,0.28,0.2,0.046,0xf7edd0)
    end
    k:box(0,-0.44,0,1.12,0.22,0.046,ink)
    Paint.face(k,0,0.32,0,0.13,0.29,ink,-38)
end

function marks.recovery(k,ink)
    k:rod(0,0.66,0,0,0.09,0,0.088,ink)
    k:cord(0.113,ink,{0,0.09,0,0.33,-0.14,0,0.29,-0.46,0,0,-0.59,0,-0.28,-0.48,0,-0.38,-0.19,0})
end

function marks.used(k,ink)
    for s=-1,1,2 do k:loop(s*0.31,s*0.13,0,0.413,0.413,0.091,ink,true,16) end
end

function marks.tuner(k,ink)
    for i=-1,1 do Paint.face(k,i*0.47,0,0,0.224,1.19,i==1 and 0xff5478 or ink,-24) end
end

-- A front wheel in the air: tyre, fork and handlebar.
function marks.cycles(k,ink)
    k:loop(-0.2,-0.12,0,0.46,0.46,0.11,ink,true,18)
    k:rod(-0.2,-0.12,0.05,0.3,0.56,0.05,0.075,0xf1e6d2)
    k:rod(0.08,0.62,0.05,0.62,0.42,0.05,0.07,0xf1e6d2)
end

-- The sun stands over a road that narrows towards the horizon.
function marks.classic(k,ink)
    k:rod(0,0.22,0,0,0.22,0.05,0.4,ink,24)
    for i=0,2 do k:box(0,-0.14-i*0.2,0.05,0.74+i*0.27,0.085,0.046,ink) end
end

return function(k,x,z,p)
    if k.detail>1 then return end
    marks[p.kind](k:at(x,5.18,z),p.ink)
end
