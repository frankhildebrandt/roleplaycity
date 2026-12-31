local P = require("games.linden.scenery.traces.paint")
local Materials = require("games.linden.scenery.materials")
local M = {}
local seam, clay = 0x645e54, 0xa6644b
local filler, fresh = Materials.concrete + 0x8c877c, Materials.concrete + 0xb9ae9d

-- Sweep one hexagonal section around the bow. Both ends disappear into the hinge.
local function bow(k)
    local profile = {{0.012,-0.007},{0.012,0.007},{0,0.014},{-0.012,0.007},{-0.012,-0.007},{0,-0.014}}
    local start = k.g.smooth and k.g:triangles()
    local last
    for i = -4, 4 do
        local a = math.min(3,math.max(-3,i))*math.pi/6
        local c,s = math.cos(a),math.sin(a)
        local x,y,z = 0.071+0.07*c,0.014,0.07*s
        if math.abs(i) == 4 then x,y,z = -0.072,0.032,0.055*s end
        local section = {}
        for j,p in ipairs(profile) do section[j] = {x+p[1]*c,y+p[2],z+p[1]*s} end
        if last then
            for j = 1, 6 do
                local u,v,w,t = last[j],last[j%6+1],section[j%6+1],section[j]
                local color = j == 2 and 0x8e7560 or j == 3 and 0x6a5849 or 0x594638
                k:tri(u[1],u[2],u[3], v[1],v[2],v[3], w[1],w[2],w[3],color)
                k:tri(u[1],u[2],u[3], w[1],w[2],w[3], t[1],t[2],t[3],color)
            end
        end
        last = section
    end
    if start then k.g:smooth(33,start) end
end

-- Fold the iron eye along the coping. A few turns of the cut painter are still caught in it.
function M.kaioese(k)
    P.spot(k,-0.096,0.004,0, 0.194,0.096,0x88503a,{1,0.85,1.08,0.84,1,1.15,0.72,1.02,0.92,1,1.11,0.6})
    k:box(-0.109,0.009,0, 0.144,0.018,0.171,0x67493b)
    for s = -1, 1, 2 do
        k:post(-0.15,0.018,s*0.049, 0.018,0.009,0x9b6e4b,0.014,6)
        P.sheet(k,-0.21,0.006,s*0.048, 0.051,0.009,0xb5774a,s*11)
    end
    k:rod(-0.072,0.032,-0.073, -0.072,0.032,0.073, 0.018,0x493d33,6)
    bow(k)
    k:rod(0.142,0.019,-0.009, 0.14,0.019,0.011, 0.019,0x3e6561,5)
    k:rod(0.14,0.02,0.012, 0.131,0.02,0.036, 0.02,0x537a70,5)
    k:rod(0.142,0.027,0.02, 0.189,0.009,0.014, 0.009,0x5a827b,3)
    k:rod(0.189,0.009,0.014, 0.247,0.009,0.063, 0.009,0x5a827b)
    k:rod(0.247,0.009,0.063, 0.322,0.009,0.052, 0.009,0x5a827b)
    k:tube(0.317,0.008,0.055, 0.408,0.001,0.069, 0.005,0,3,0x92a494)
    k:tube(0.319,0.009,0.049, 0.364,0.001,0.019, 0.004,0,3,0x53756b)
end

-- The roller squeezed a thin lip of tar out around the coarser aggregate.
function M.teerflicken(k)
    local edge = {1,1.08,1.16,0.91,0.83,1.06,1.03,1.11,0.99,0.75,1,1.17,0.97,1.22,0.86,0.91}
    local x,z,tar = 0.503,0,Materials.asphalt+0x292727
    for i = 1, #edge do
        local a,r = i*2*math.pi/#edge, edge[i%#edge+1]
        local u,v = 0.503*r*math.cos(a),0.321*r*math.sin(a)
        k:tri(0,0.011,0, u,0.011,v, x,0.011,z,Materials.road+0x393834)
        k:tri(x,0.011,z, u,0.011,v, u*1.07,0,v*1.07,tar)
        k:tri(x,0.011,z, u*1.07,0,v*1.07, x*1.07,0,z*1.07,tar)
        x,z = u,v
    end
    P.stroke(k,0.013,0.013,0x242321, {0.304,-0.176, 0.216,-0.137, 0.192,-0.079, 0.101,-0.093})
    for i = 1, 7 do
        P.sheet(k,math.sin(i*2)*0.319,0.013,math.sin(i*1.19)*0.132, 0.027+i%3*0.011,0.019,0x5e5950,i*11)
    end
end

function M.ziegelersatz(k)
    P.sheet(k,0,0.005,0, 0.51,0.257,seam)
    for i = -1, 1, 2 do
        P.sheet(k,i*0.121,0.007,-0.059, 0.232,0.104,clay)
        P.sheet(k,i*0.181,0.007,0.059, 0.11,0.106,0x93604c)
    end
    P.sheet(k,0,0.007,0.059, 0.232,0.106,0xc58263)
end

-- Flare the foot slightly so the worn arris catches light above the mortar.
local function inset(k,x,tint,rim,base)
    base = base or 0.005
    local u,v = rim[#rim-1],rim[#rim]
    for i = 1, #rim, 2 do
        local a,b = rim[i],rim[i+1]
        k:tri(x,0.011,0, u,0.011,v, a,0.011,b,tint)
        local left,right = x+(u-x)*1.01,x+(a-x)*1.01
        k:tri(u,0.011,v, left,base,v*1.01, right,base,b*1.01,filler)
        k:tri(u,0.011,v, right,base,b*1.01, a,0.011,b,filler)
        u,v = a,b
    end
end

function M.plattentausch(k)
    k:box(0,0.0025,0, 1,0.005,0.625,Materials.concrete+0x777064)
    inset(k,-0.244,Materials.concrete+0xbdb6a9, {-0.48,-0.3, -0.48,0.294, -0.103,0.294, -0.076,0.26,
                                               -0.013,0.253, -0.013,-0.27, -0.036,-0.299})
    inset(k,0.244,Materials.concrete+0xd1c7b5, {0.008,-0.299, 0.008,0.3, 0.44,0.3, 0.481,0.265,
                                             0.481,0.222, 0.431,0.165, 0.469,0.133, 0.481,0.08, 0.481,-0.295})
    k:tri(0.431,0.011,0.165, 0.5,0.006,0.18, 0.5,0.006,0.15,seam)
    P.stroke(k,0.013,0.009,0x867969, {0.432,0.165, 0.354,0.162, 0.289,0.098})
end

function M.kabelschlitz(k)
    k:box(0,0.0025,0, 1.65,0.005,0.23,Materials.concrete+seam)
    inset(k,0,filler, {-0.81,-0.084, -0.81,0.061, -0.74,0.083, -0.196,0.083, -0.124,0.064, 0.026,0.091,
                       0.807,0.091, 0.807,-0.06, 0.612,-0.09, 0.468,-0.081, 0.318,-0.063, 0.272,-0.09})
    P.stroke(k,0.013,0.014,seam, {-0.526,-0.076, -0.497,0.005, -0.512,0.076})
    P.sheet(k,0.529,0.013,0.004, 0.023,0.162,seam,-4)
    P.sheet(k,0.55,0.013,0.014, 0.009,0.117,fresh,-4)
end

function M.nahtverguss(k)
    P.stroke(k,0.006,0.054,seam, {-0.77,-0.21, -0.5,-0.17, -0.28,0.13, 0.28,0.13, 0.46,-0.06, 0.83,0.01})
    for i = -1, 1 do P.sheet(k,i*0.127,0.008,0.13, 0.03,0.217,filler) end
end

function M.setzsteinbogen(k)
    for i = -3, 3 do
        local a = i*0.238
        P.sheet(k,math.sin(a)*0.63,0.007,math.cos(a)*0.63-0.52, 0.125,0.153,i%2 == 0 and clay or 0x845d4c,math.deg(a))
    end
    P.sheet(k,0,0.006,-0.078, 0.21,0.197,0xaa876d)
end

function M.stopfbeton(k)
    inset(k,0,filler, {-0.492,-0.129, -0.492,0.212, -0.202,0.212, -0.138,0.24, -0.074,0.199,
                       0.16,0.227, 0.204,0.208, 0.342,0.218, 0.459,0.073, 0.485,-0.014,
                       0.412,-0.132, 0.311,-0.118, 0.145,-0.169, -0.035,-0.106, -0.123,-0.151, -0.241,-0.111},0)
    for i = 0, 3 do P.sheet(k,-0.36,0.013,i*0.056-0.032, 0.178-i*0.016,0.013,fresh,-16+i) end
end

-- A small dog crossed the fresh patch before it set. Each pad left a raised rim on one side.
function M.pfotenspur(k)
    local pad = {1,0.82,1.06,0.88,1.13,0.78,1.12,0.86,1.05,0.82}
    local toe = {1,0.8,1,1,1,0.76}
    for s = -1, 1, 2 do
        local x,z = 0.042+s*0.14, 0.024-s*0.068
        P.spot(k,x,0.002,z, 0.034,0.035,fresh,pad)
        P.spot(k,x+0.004,0.004,z, 0.03,0.034,seam,pad)
        for side = -1, 1, 2 do
            P.spot(k,x+0.04,0.003,z+side*0.042, 0.016,0.013,seam,toe)
            P.spot(k,x+0.062,0.003,z+side*0.015, 0.018,0.014,seam,toe)
        end
    end
end

function M.eisenklammer(k)
    P.stroke(k,0.005,0.028,seam, {-0.43,0, -0.19,0.04, 0.07,-0.03, 0.38,0.07})
    P.stroke(k,0.005,0.013,seam, {0.077,-0.024, 0.016,-0.123, 0.053,-0.224})
    for s = -1, 1, 2 do
        P.spot(k,s*0.181,0.006,0.11, 0.081,0.066,0x986346,{1,0.87,1.3,0.93,0.81,1.15,0.97})
        k:box(s*0.16,0.006,0.01, 0.052,0.012,0.263,0x645749,s*12)
        P.sheet(k,s*0.148,0.014,0.014, 0.009,0.123,0x9b9383,s*12)
        for t = -1, 1, 2 do k:post(s*(0.16+t*0.021),0.012,0.01+t*0.099, 0.017,0.008,0x8b8170) end
    end
end

-- Cast bars have a narrow polished shoulder. Their ends and underside are inside the frame.
local function bar(k,x)
    local u,v = x-0.012,0.008
    for _,p in ipairs({{-0.012,0.016},{-0.008,0.02},{0.008,0.02},{0.012,0.016},{0.012,0.008}}) do
        local a,b = x+p[1],p[2]
        local color = a == u and 0x403f38 or b > v and 0x848579 or 0x555954
        k:tri(u,v,-0.104, u,v,0.104, a,b,0.104,color)
        k:tri(u,v,-0.104, a,b,0.104, a,b,-0.104,color)
        u,v = a,b
    end
end

-- A curled leaf bridges the last two bars above the dark throat of the drain.
function M.schlitzrost(k)
    P.spot(k,-0.044,0.005,0, 0.279,0.176,0x796b59,{1,1.1,0.89,1.23,1.08,0.79,1,1.18,0.85,1.07,0.84,1})
    k:box(0,0.004,0, 0.412,0.008,0.268,0x252c2b)
    for s = -1, 1, 2 do
        k:box(0,0.014,s*0.117, 0.404,0.012,0.026,0x555954)
        bar(k,s*0.189)
        P.spot(k,s*0.189,0.021,-s*0.071, 0.006,0.008,0x292f2a,{1,1,1,1,1,1})
        P.sheet(k,s*0.055,0.022,s*0.106, 0.173,0.004,0x8d8c7c)
    end
    for i = -2, 2 do bar(k,i*0.063) end
    k:tri(0.042,0.016,0.026, 0.101,0.038,0.092, 0.167,0.02,0.111,Materials.leaves+0xb78135)
    k:tri(0.042,0.016,0.026, 0.167,0.02,0.111, 0.14,0.041,0.049,Materials.leaves+0x93612c)
end

function M.abdeckblech(k)
    k:box(0,0.005,0, 0.81,0.01,0.52,0x686f6b)
    for i = -3, 3 do P.sheet(k,i*0.089,0.012,0, 0.023,0.39,0x7d8179) end
    for s = -1, 1, 2 do
        k:post(s*0.363,0.01,-0.213, 0.022,0.009,0x444b48,0.017,6)
        P.sheet(k,0.274+s*0.023,0.014,0.126, 0.136,0.007,0xb7b09d,51+s*3)
    end
    k:post(-0.363,0.01,0.213, 0.022,0.009,0x444b48,0.017,6)
    P.spot(k,0.363,0.012,0.213, 0.039,0.035,0x925a37,{1,0.82,1,1.7,1.14,1.36,0.72})
    P.spot(k,0.363,0.014,0.213, 0.016,0.016,0x2f3736,{1,1,1,1,1,1})
end

function M.schieberdeckel(k)
    P.spot(k,0,0.005,0, 0.237,0.213,0x796b59,{1,0.93,1.08,0.96,1.15,1,1.07,0.93,1.12,1,0.94,1.04})
    k:post(0,0,0, 0.189,0.012,0x4c4943,0.186,12)
    k:post(0,0.012,0, 0.158,0.006,0x737973,0.158,12)
    P.sheet(k,0,0.019,0, 0.065,0.064,0x383c39)
    for s = -1, 1, 2 do
        P.sheet(k,s*0.09,0.02,0, 0.029,0.117,0x454942)
        P.sheet(k,s*0.111,0.02,0, 0.008,0.089,0x9ea094)
    end
end

function M.falschesformat(k)
    P.sheet(k,0,0.006,0, 0.693,0.249,seam)
    for i = -2, 1 do P.sheet(k,i*0.142+0.011,0.008,0, 0.132,0.229,fresh) end
    P.sheet(k,0.276,0.008,-0.064, 0.101,0.101,clay)
    P.sheet(k,0.276,0.008,0.061, 0.101,0.102,0x95513d)
end

function M.messnagel(k)
    P.sheet(k,0,0.006,0, 0.381,0.024,0xc9954f,38)
    P.sheet(k,0,0.006,0, 0.271,0.026,0xc9954f,-52)
    k:post(0,0,0, 0.048,0.015,0x937046,0.034,6)
    k:post(0,0.015,0, 0.015,0.007,0xdaad5a)
end

function M.alterpfosten(k)
    P.sheet(k,0,0.005,0, 0.283,0.281,0x8a6c58)
    k:box(0,0.008,0, 0.235,0.016,0.231,0x855338)
    P.sheet(k,0,0.019,0, 0.117,0.125,0x544238)
    P.sheet(k,0,0.021,0, 0.09,0.101,0xa18e78)
    for s = -1, 1, 2 do k:post(s*0.082,0.016,s*0.078, 0.02,0.021,0x68422b,0.017,6) end
end

return M
