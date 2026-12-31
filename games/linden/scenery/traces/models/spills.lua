local P = require("games.linden.scenery.traces.paint")
local Materials = require("games.linden.scenery.materials")
local M = {}
local oil, wet, mud, chalk = 0x484542, 0x655f57, 0x89654b, 0xdcd3bc

-- Join successive X, Z and half-width samples along a single shared edge.
local function ribbon(k, y, color, points)
    for i = 1, #points-3, 3 do
        local x, z, r = points[i], points[i+1], points[i+2]
        local u, v, t = points[i+3], points[i+4], points[i+5]
        k:tri(x,y,z-r, x,y,z+r, u,y,v+t, color)
        k:tri(x,y,z-r, u,y,v+t, u,y,v-t, color)
    end
end

function M.oelhaut(k)
    P.spot(k,0,0.005,0, 0.62,0.39,oil,{
        1,0.95,0.81,0.83,1.03,1.08,0.94,0.9,0.99,0.94,0.72,0.81,
        1.07,1.12,0.98,0.77,0.74,0.94,1,0.96,1.08,1.05,0.81,0.93,
    })
    P.spot(k,-0.16,0.007,-0.03, 0.31,0.206,Materials.glass+0x383a40,
           {1,0.81,0.82,1.09,1,0.73,0.86,1,1.05,1.09,0.97,0.93})
    ribbon(k,0.009,0x615463, {-0.44,0.025,0.004, -0.26,0.085,0.026, -0.09,0.058,0.032,
                              0.083,0.011,0.014, 0.217,-0.017,0.003})
    ribbon(k,0.009,0x526966, {-0.33,0.13,0.004, -0.16,0.146,0.018, 0.025,0.089,0.024,
                              0.179,0.041,0.018, 0.365,0.066,0.003})
    k:tri(-0.177,0.009,0.19, -0.041,0.009,0.178, 0.132,0.009,0.091,0x857460)
    P.spot(k,0.71,0.005,-0.08, 0.073,0.052,oil,{1,0.93,1,0.84,1,1.12,0.94,0.97})
end

-- The first drop is next to the pan. Each later drop is smaller and further away.
function M.tropfspur(k)
    for i = 0, 5 do
        local x, z, r = i*i*0.015+i*0.163-0.61, math.cos((i+1)*2)*0.092, 0.09-i*0.011
        P.spot(k,x,0.005,z, r,r*0.85,oil,{1.19,0.98,1,0.93,0.87,0.96,1,0.91})
        if i < 3 then P.sheet(k,x,0.007,z+r*0.34, r*0.87,0.009,0x676863,7*i) end
    end
end

-- Two slivers of packing ice feed a narrowing runnel towards local +X.
function M.schmelzwasser(k)
    P.spot(k,-0.459,0.005,0, 0.21,0.132,0x607472,{1,0.82,1.12,0.68,1,0.78,1.03,1.1})
    ribbon(k,0.007,0x78918c, {-0.59,0.008,0.021, -0.45,0.013,0.089, -0.29,-0.034,0.047,
                              -0.078,0.027,0.034, 0.016,0.011,0.052, 0.24,-0.044,0.016,
                              0.358,-0.026,0.023, 0.503,-0.053,0.004})
    P.spot(k,0.576,0.005,-0.071, 0.041,0.023,0x758785,{1,0.8,1,1.3,1,0.92})
    P.sheet(k,-0.068,0.009,0.034, 0.105,0.012,0xb7ccc2,-10)
    k:post(-0.521,0,0.031, 0.056,0.052,0xb4cdcc,0.029,4)
    k:post(-0.397,0,-0.045, 0.045,0.034,0xd4e1da,0.024,3)
end

-- The three skids match the bottom boards of the pallet. Chips collect at the end of the drag.
function M.frachtabrieb(k)
    for i = -1, 1 do
        local z, x = i*0.253, 0.703+i*0.066
        ribbon(k,0.005,0x937961, {-0.823+i*i*0.137,z-0.012,0.006, -0.371,z,0.023,
                                  0.294,z+0.006,0.034, x,z,0.009})
        P.sheet(k,0.081*i,0.007,z-0.006, 0.819+i*0.216,0.011,0x695748,-1)
        P.sheet(k,0.29,0.007,z+0.019, 0.317-i*0.089,0.009,0xc3a372,2)
        k:tri(x-0.06,0,z, x,0.021,z+0.009, x+0.049,0,z-0.029,0xcba477)
        k:tri(x-0.06,0,z, x-0.015,0,z+0.031, x,0.021,z+0.009,0x92613d)
        k:tri(x+0.049,0,z-0.029, x,0.021,z+0.009, x-0.015,0,z+0.031,0xae7951)
    end
end

function M.kaffeelache(k)
    P.spot(k,-0.073,0.005,-0.012, 0.206,0.138,0x996c49,{1.42,0.81,1,1.17,0.92,1.11,1,0.71,0.98,1.07,0.97})
    P.spot(k,-0.073,0.007,-0.012, 0.189,0.122,0xa67953,{1.42,0.8,1,1.12,0.93,1.1,1,0.71,0.98,1.07,0.97})
    P.spot(k,0.147,0.009,0.048, 0.10,0.044,0x996c49,{1.47,1.1,0.9,1.36,1,0.93,1,0.96})
    for i = 1, 4 do
        local r = 0.036-i*0.006
        P.spot(k,0.213+0.046*i,0.007,0.036+0.061*math.sin(i*2), r,r,0x956546,{1,0.79,1,1,0.83,0.91})
    end
    P.sheet(k,-0.132,0.009,0.046, 0.093,0.009,0xc79969,-12)
end

function M.salzausbluehung(k)
    ribbon(k,0.006,0xcac1ae, {-0.74,0,0.008, -0.36,0.12,0.043, -0.17,0.03,0.018,
                              0.14,0.07,0.049, 0.4,-0.08,0.026, 0.68,-0.03,0.003})
    for i = -5, 5 do
        P.sheet(k,i*0.128,0.008,math.sin(i)*0.049, 0.038+i%3*0.023,0.032,chalk,27*i)
    end
end

-- The heel leaves a solid print. Only the chevrons under the ball of the foot picked up mud.
function M.fussspur(k)
    for s = -1, 1, 2 do
        local x, z = s*0.093, s*0.224
        P.spot(k,x,0.005,z+0.097, 0.052,0.046,mud,{1,1.06,1,0.9,1.21,1.18})
        for i = 0, 2 do
            for side = -1, 1, 2 do
                local u = x+side*0.029+s*i*0.005
                local width = i == 0 and s ~= side and 0.031 or 0.048
                P.sheet(k,u,0.005,z-i*0.034, width,0.019,i == 1 and 0x785b48 or mud,-side*14)
            end
        end
        P.sheet(k,x+s*0.017,0.005,z-0.108, 0.076,0.019,mud,-s*9)
    end
end

-- Offset the outer edge for a slanted tread block. Neighbouring arcs can share an edge.
local function arc(k, centre, inner, outer, a, b, rake, color)
    local x, z = inner*math.sin(a), centre-inner*math.cos(a)
    local u, v = inner*math.sin(b), centre-inner*math.cos(b)
    local p, q = outer*math.sin(a+rake), centre-outer*math.cos(a+rake)
    local r, s = outer*math.sin(b+rake), centre-outer*math.cos(b+rake)
    k:tri(p,0.005,q, x,0.005,z, u,0.005,v,color)
    k:tri(p,0.005,q, u,0.005,v, r,0.005,s,color)
end

-- Rust follows the barrel's 238 mm foot. One side dried before the barrel moved.
function M.fassabdruck(k)
    local step = math.pi/11
    for i = 0, 18 do
        local a = i*step
        local crust = i%5 == 2 or i > 15
        arc(k,0,0.224,0.248+i%3*0.006, a,a+step*(crust and 0.72 or 1),0,crust and 0x9e7051 or 0x854c35)
    end
    P.spot(k,0.11,0.007,-0.22, 0.09,0.064,0x975e43,{1,0.7,0.81,1.3,1,0.9})
end

function M.reifenbogen(k)
    for i = -6, 5 do
        local a = i*0.08
        local edge = math.abs(i+0.5) > 4 and 0x807567 or wet
        arc(k,1.28,1.246,1.294, a+0.018,a+0.077,-0.018,edge)
        arc(k,1.28,1.311,1.34, a,a+0.08,0,0x756b60)
        if i ~= -3 and i ~= 4 then arc(k,1.28,1.355,1.395, a,a+0.062,0.015,edge) end
    end
end

function M.radspur(k)
    for i = -7, 6 do
        local a = i*0.062
        arc(k,1.62,1.614,1.652, a,a+0.044,i%2 == 0 and -0.008 or 0.008,wet)
    end
end

function M.kalkspritzer(k)
    P.spot(k,0.046,0.005,0, 0.083,0.148,chalk,{1,0.63,1.3,0.58,1,0.73,1.16,0.88})
    for i = 1, 7 do
        P.sheet(k,math.sin(i*2)*i*0.05,0.006,math.cos(i*2)*0.19, 0.071,0.027,chalk,23*i)
    end
end

function M.schlammfahne(k)
    P.spot(k,0.184,0.006,0.021, 0.49,0.151,mud,{1,0.92,1,0.41,1.13,0.64,1.15,1.59,0.92,0.71,0.96,1.21,1,0.79})
    P.spot(k,0.43,0.007,-0.01, 0.34,0.24,0x765a42,{1,0.43,1,0.83,1.21,1.1,0.96,0.72,1.2})
    ribbon(k,0.009,0x94704d, {-0.37,0.079,0.003, 0.13,0.06,0.016, 0.43,0.1,0.009})
    for i = 1, 6 do
        P.sheet(k,-0.16-i*0.108,0.007,math.cos(i*2)*0.141, 0.151-i*0.014,0.039,mud,4*i)
    end
end

function M.wasserstand(k)
    P.spot(k,0,0.005,0, 0.49,0.28,wet,{1,0.76,1,0.71,1,1.14,0.71,0.57,1.3,1.1})
    P.spot(k,0.015,0.007,0, 0.44,0.237,0x79817a,{1,0.71,1,0.6,1,1.02,0.72,0.59,1.2,1.13})
    P.sheet(k,0.132,0.009,-0.064, 0.204,0.019,0xabb7aa)
    P.sheet(k,0.04,0.009,-0.021, 0.11,0.013,0xb7b9aa)
end

function M.saegehaeufchen(k)
    k:post(0,0,0, 0.167,0.054,0xbb9254,0.031,7)
    for i = 1, 8 do
        P.sheet(k,math.sin(i)*i*0.043,0.006,math.cos(i)*0.19, 0.071,0.029,0xd4ac70,i*17)
    end
    k:rod(-0.11,0.042,0.061, 0.13,0.052,-0.04, 0.012,0x97683c,4)
end

function M.farbpinselstrich(k)
    for i = -2, 2 do
        local length = 0.52-i*i*0.047
        P.sheet(k,length/2-0.22,0.006,i*0.032, length,0.03,i == 1 and 0x205d61 or 0x297474)
    end
    ribbon(k,0.008,0x256264, {0.17,0.062,0.014, 0.29,0.072,0.011, 0.38,0.11,0.003})
end

function M.kettenfett(k)
    ribbon(k,0.005,oil, {-0.343,0.034,0.004, -0.219,0.019,0.033, 0,0.009,0.014,
                         0.144,0.023,0.019, 0.371,0.064,0.004})
    for i = 0, 11 do
        P.sheet(k,i*0.058-0.31,0.007,-0.045+(i-5)^2*0.0015, 0.038,0.019,wet,13-i*3)
    end
end

return M
