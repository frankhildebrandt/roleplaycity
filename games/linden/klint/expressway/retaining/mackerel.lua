local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.klint.expressway.retaining.paint")
local tint,stone = Paint.tint,Paint.wall
local ink,deep,sea,foam,bone,red,ochre = unpack(M.palette(M.concrete,{
    0x28383b,0x34565a,0x64978c,0x98b29e,0xd3c69f,0x99523f,0xcc8c56,
}))

-- Sweep a paint stroke through its lower and upper edges, including pointed ends.
local function stroke(k,d,low,high,points)
    local a = tint(k,low,low,low,high)
    local b = tint(k,high,low,high,high)
    local x,y,h = points[1],points[2],points[3]
    for i=4,#points,3 do
        local u,v,w = points[i],points[i+1],points[i+2]
        local start = y==h and tint(k,low,stone,low,high) or a
        local finish = v==w and tint(k,high,low,stone,high) or b
        if v<w then k:tri(x,y,d, u,v,d, u,w,d,start) end
        if y<h then k:tri(x,y,d, u,w,d, x,h,d,finish) end
        x,y,h = u,v,w
    end
end

local function slash(k,d,color,x,y,u,v,a,b)
    k:tri(x,y,d, u,v,d, a,b,d,tint(k,color,color,color,stone))
end

-- The fork, swept fins and jaw share a broken blue-black outline.
local function fish(k)
    stroke(k,0.007,ink,deep,{
        0.41,2.14,2.14, 0.72,1.66,1.96, 1.06,1.32,1.75, 1.34,1.27,1.51,
    })
    stroke(k,0.007,ink,deep,{
        0.32,0.43,0.43, 0.69,0.55,0.82, 1.06,0.82,1.32, 1.34,1.14,1.27,
    })
    stroke(k,0.007,ink,deep,{
        1.34,1.14,1.51, 1.62,1.16,1.52, 2.08,1.02,1.78, 2.44,0.93,2.02,
        2.76,0.88,2.19, 3.17,0.87,2.35, 3.65,0.94,2.45, 4.08,1.04,2.47,
        4.49,1.24,2.43, 4.88,1.49,2.32, 5.26,1.81,2.15, 5.44,2.04,2.04,
    })
    stroke(k,0.007,deep,ink,{
        2.33,2.63,2.63, 2.76,2.19,2.61, 3.17,2.35,2.5, 3.65,2.45,2.45,
    })
    stroke(k,0.007,ink,deep,{2.41,0.48,0.48, 2.76,0.61,0.88, 3.17,0.87,0.87})
    stroke(k,0.01,red,ochre,{0.66,1.95,1.95, 0.96,1.5,1.72, 1.36,1.37,1.43})
    stroke(k,0.01,deep,sea,{0.54,0.58,0.58, 0.97,0.86,1.05, 1.17,1.06,1.31, 1.36,1.22,1.37})
    stroke(k,0.01,sea,deep,{
        1.36,1.33,1.43, 1.93,1.34,1.61, 2.5,1.39,1.99, 3.1,1.5,2.25,
        3.64,1.63,2.37, 4.12,1.78,2.39, 4.55,1.91,2.32, 4.92,1.97,2.21, 5.3,2.04,2.04,
    })
    stroke(k,0.01,foam,bone,{
        1.36,1.22,1.33, 1.93,1.18,1.34, 2.5,1.01,1.39, 3.1,0.96,1.5,
        3.64,1.02,1.63, 4.12,1.16,1.78, 4.55,1.38,1.91, 4.92,1.66,1.97, 5.3,2.04,2.04,
    })
    stroke(k,0.01,deep,sea,{2.54,2.56,2.56, 2.81,2.3,2.53, 3.26,2.42,2.42})
end

-- Hooked bars, the gill cover and a copper pectoral fin.
local function markings(k)
    for _,bar in ipairs({
        {2.06,1.71,0.21},{2.31,1.88,0.35},{2.57,2.02,0.28},{2.84,2.16,0.56},
        {3.15,2.26,0.43},{3.47,2.33,0.49},{3.78,2.39,0.28},
    }) do
        local x,y,h = unpack(bar)
        stroke(k,0.013,deep,ink,{
            x-0.09,y,y, x,y-0.54*h,y+0.037, x+0.093,y-h,y-0.34*h, x+0.15,y-0.83*h,y-0.83*h,
        })
    end
    stroke(k,0.013,ink,deep,{4.01,1.92,1.92, 4.07,1.61,2.18, 4.15,1.46,2.29, 4.22,1.41,1.55, 4.44,1.39,1.39})
    stroke(k,0.013,red,ochre,{2.94,1.19,1.19, 3.32,1.2,1.44, 3.74,1.39,1.63, 3.99,1.65,1.65})
    stroke(k,0.013,ink,ink,{4.9,1.87,1.87, 5.13,1.87,1.94, 5.39,2,2})
    stroke(k,0.013,ink,ink,{4.48,2.08,2.08, 4.55,1.95,2.2, 4.68,1.92,2.23, 4.79,1.99,2.15, 4.81,2.08,2.08})
    local x,y = 4.65,2.075
    local rim = tint(k,ochre,ochre,ochre,bone)
    local shine = tint(k,bone,ochre,bone,bone)
    local a,b = 1,0
    for i=1,10 do
        local u,v = math.cos(i*math.pi/5),math.sin(i*math.pi/5)
        k:tri(x+a*0.12,y+b*0.11,0.016, x+u*0.12,y+v*0.11,0.016, x+u*0.065,y+v*0.065,0.016,rim)
        k:tri(x+a*0.12,y+b*0.11,0.016, x+u*0.065,y+v*0.065,0.016, x+a*0.065,y+b*0.065,0.016,shine)
        a,b = u,v
    end
end

-- Flecks in the wake still carry pigment at their centres. The mist thins to bare concrete.
local function spray(k)
    for _,spot in ipairs({
        {0.29,1.97,0.071,deep},{0.375,1.865,0.022,sea},{0.206,2.07,0.025,ink},
        {0.335,2.135,0.018,deep},{0.44,2.27,0.043,sea},
        {1.53,2.54,0.061,red},{1.37,2.57,0.031,ochre},{1.6,2.64,0.016,red},
        {1.7,2.72,0.036,ochre},{2.92,2.86,0.023,red},{3.17,2.92,0.056,ochre},
        {5.4,1.34,0.085,sea},{5.52,1.39,0.033,foam},{5.54,1.18,0.022,deep},
        {5.34,1.21,0.037,sea},{5.71,1.57,0.048,deep},{5.79,1.52,0.018,sea},
        {4.92,0.73,0.041,ochre},{4.76,0.62,0.023,red},{4.83,0.58,0.016,ochre},
    }) do
        local x,y,r,color = unpack(spot)
        local fade = tint(k,color,color,stone,stone)
        local a,b = x+r,y
        for i=1,5 do
            local u = x+r*math.cos(i*2*math.pi/5)
            local v = y+r*math.sin(i*2*math.pi/5)
            k:tri(x,y,0.004, a,b,0.004, u,v,0.004,fade)
            a,b = u,v
        end
    end
end

local function wake(k)
    stroke(k,0.004,red,ochre,{
        0.58,1.39,1.39, 1.21,1.58,1.94, 2.04,1.78,2.48, 2.72,2.13,2.73, 3.37,2.52,2.8, 3.9,2.81,2.81,
    })
    stroke(k,0.004,deep,sea,{
        0.46,0.24,0.24, 1.03,0.33,0.52, 1.68,0.46,0.88, 2.2,0.51,0.93,
        2.89,0.47,0.79, 3.69,0.55,0.86, 4.52,0.79,1.18, 5.02,1.17,1.51, 5.62,1.67,1.67,
    })
    stroke(k,0.007,sea,foam,{0.93,0.42,0.42, 1.64,0.61,0.79, 2.09,0.72,0.86, 2.44,0.78,0.78})
    stroke(k,0.007,sea,bone,{3.02,0.51,0.51, 3.85,0.64,0.78, 4.52,0.9,1.07, 5.26,1.49,1.49})
end

-- The nozzle spits at the end of a pass. Little flakes let the original wall show through.
local function wear(k)
    spray(k)
    slash(k,0.007,ochre,1.83,2.59, 1.12,2.08, 2.13,2.71)
    slash(k,0.007,red,3.54,2.67, 4.21,2.79, 4.54,2.92)
    slash(k,0.007,ochre,4.69,0.88, 4.23,0.58, 5.21,1.1)
    slash(k,0.01,foam,1.32,0.59, 1.76,0.78, 0.99,0.6)
    slash(k,0.013,bone,1.16,1.47, 1.78,1.51, 1.95,1.55)
    slash(k,0.013,bone,2.84,2.35, 2.54,2.48, 2.96,2.26)
    slash(k,0.016,foam,2.15,1.63, 3.54,1.94, 3.82,2.06)
    slash(k,0.016,bone,3.57,1.48, 3.08,1.24, 3.77,1.53)
    slash(k,0.016,bone,4.72,2.28, 4.36,2.31, 4.94,2.17)
    slash(k,0.019,bone,4.61,2.085, 4.648,2.11, 4.62,2.144)
    for _,drop in ipairs({
        {0.72,0.62,0.25,ink},{1.59,1.22,0.19,sea},{2.14,0.9,0.55,deep},
        {2.21,0.84,0.24,deep},{3.65,0.74,0.51,sea},{4.57,1.32,0.33,red},{4.63,1.37,0.67,red},
    }) do
        local x,y,h,color = unpack(drop)
        slash(k,0.013,color,x+0.018,y, x-0.013,y, x,y-h)
    end
    for i,chip in ipairs({
        {0.87,1.84,0.074},{1.23,0.97,0.082},{1.85,1.43,0.038},{2.18,0.72,0.055},
        {2.42,1.08,0.092},{2.5,1.13,0.029},{2.57,1.12,0.02},{2.7,2.41,0.05},
        {3.01,2.14,0.035},{3.05,2.08,0.024},{3.53,0.69,0.09},{3.78,1.4,0.061},
        {4.21,1.65,0.046},{4.27,1.6,0.02},{4.76,1.01,0.038},{4.93,2.22,0.036},
        {1.22,1.89,0.084},{1.33,1.96,0.037},{1.23,1.82,0.026},{1.09,1.86,0.014},
        {2.21,0.99,0.133},{2.38,1.01,0.024},{2.25,1.08,0.018},{2.36,1.15,0.009},
        {4.86,1.53,0.061},{4.92,1.65,0.046},{4.81,1.61,0.022},{4.86,1.59,0.012},
    }) do
        local x,y,r = unpack(chip)
        local h = r*(0.2+i%4*0.13)
        local v = (i%5-2)*h*0.38
        k:tri(x-r,y-v,0.019, x+r*0.4,y-h,0.019, x+r,y+v,0.019,stone)
        k:tri(x-r,y-v,0.019, x+r,y+v,0.019, x-r*0.23,y+h*0.5,0.019,stone)
    end
end

-- From the avenue the flank, fork and two broad passes of spray carry the silhouette.
local function distant(k)
    stroke(k,0.004,red,ochre,{
        0.58,1.39,1.39, 1.81,1.72,2.39, 2.84,2.16,2.79, 3.9,2.81,2.81,
    })
    stroke(k,0.004,deep,sea,{
        0.46,0.24,0.24, 1.77,0.44,0.93, 3.85,0.56,0.92, 5.62,1.67,1.67,
    })
    stroke(k,0.007,ink,deep,{0.41,2.14,2.14, 0.98,1.32,1.8, 1.34,1.27,1.51})
    stroke(k,0.007,ink,deep,{0.32,0.43,0.43, 0.98,0.78,1.32, 1.34,1.14,1.27})
    stroke(k,0.007,sea,deep,{
        1.34,1.14,1.51, 2.6,0.86,2.12, 3.6,0.92,2.47, 4.54,1.24,2.43, 5.44,2.04,2.04,
    })
    stroke(k,0.01,foam,bone,{
        1.36,1.22,1.33, 2.72,0.95,1.41, 3.63,1.01,1.62, 4.59,1.37,1.92, 5.3,2.04,2.04,
    })
    stroke(k,0.01,deep,ink,{2.33,2.63,2.63, 2.76,2.11,2.61, 3.65,2.45,2.45})
    stroke(k,0.013,red,ochre,{2.94,1.19,1.19, 3.54,1.29,1.56, 3.99,1.65,1.65})
    stroke(k,0.013,ink,bone,{4.48,2.08,2.08, 4.65,1.92,2.23, 4.81,2.08,2.08})
end

-- One six-metre pour beside East Cut Avenue.
return function(k)
    if k.detail>=2 then return distant(k) end
    wake(k)
    fish(k)
    markings(k)
    if k.detail==0 then wear(k) end
end
