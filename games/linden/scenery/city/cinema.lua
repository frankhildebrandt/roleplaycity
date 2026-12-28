local C = require("games.linden.scenery.traces.palette")
local face = require("games.linden.scenery.traces.paint").face
local iron, night, glow = 0x25383e, 0x173744, 0x18ffdc93
local line = 0.252

-- Original poster for the summer cinema. The silhouettes follow the tide and the falling sun.
local function poster(k)
    face(k,0,2.573,line, 5.84,3.126,0x457a88)
    face(k,0,2.27,line+0.006, 5.84,1.228,0xd78e55)
    k:rod(0.858,2.637,line+0.012, 0.858,2.637,line+0.027, 1.203,0xffcb65,24)
    for i = 1, 5 do
        face(k,-1.47,3.92-i*0.422,line+0.031, 2.92,0.323,0x51858b,-13)
    end
    face(k,0,1.499,line+0.037, 5.84,0.975,night)
    for i = 1, 15 do
        local x = -2.708+i*0.25
        face(k,x,1.897+(i%3)*0.143,line+0.041, 0.272,0.481,night)
    end
    face(k,-2.083,2.758,line+0.049, 0.124,1.607,night)
    face(k,-1.838,3.409,line+0.049, 1.534,0.125,night,-8)
    face(k,-1.236,3.007,line+0.051, 0.038,0.592,night)
    face(k,-1.236,2.791,line+0.053, 0.284,0.126,night)
    face(k,2.297,2.636,line+0.049, 0.32,1.363,night)
    face(k,2.297,3.09,line+0.055, 0.405,0.211,0xffcf6a)
    k:tri(2.025,3.321,0.307, 2.572,3.321,0.307, 2.287,3.615,0.307,night)
    for i = 1, 3 do
        local x, y = 0.614+i*0.421, 3.481-i%2*0.227
        for s = -1, 1, 2 do face(k,x+s*0.069,y,0.318, 0.177,0.031,night,s*26) end
    end
    for i = 1, 8 do
        face(k,1.307+0.26*math.sin(5*i),1.565-i*0.062,0.322, 1.298-i*0.122,0.025,C.ochre)
    end
    k:tri(0.516,1.884,0.342, 0.834,1.558,0.342, 2.021,1.884,0.342,C.red)
    k:tri(0.834,1.558,0.342, 1.677,1.568,0.342, 2.021,1.884,0.342,C.red)
    face(k,1.104,1.982,0.34, 0.597,0.224,C.cream)
    face(k,1.254,2.015,0.35, 0.193,0.101,night)
    face(k,1.406,2.321,0.35, 0.032,0.947,night)
    k:tri(1.412,2.452,0.361, 1.789,2.557,0.361, 1.412,2.734,0.361,C.red)
end

return function(k)
    for s = -1, 1, 2 do
        k:box(s*2.821,2.241,0, 0.218,4.783,0.279,iron)
        k:box(s*2.821,0.195,0, 0.756,0.547,0.881,C.stone)
    end
    k:box(0,2.591,0, 6.319,3.486,0.422,iron)
    k:box(0,4.589,0, 4.77,0.653,0.45,0x793833)
    if k.detail > 1 then return end
    poster(k)
    for s = -1, 1, 2 do
        k:box(0,4.582+s*0.283,0.231, 4.63,0.035,0.041,C.ochre)
        if k.detail == 0 then
            for i = 0, 10 do k:oval(3.043*s,1.055+i*0.309,0.251, 0.048,0.048,0.048,4,glow) end
        end
    end
end
