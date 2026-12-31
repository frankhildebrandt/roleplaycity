local P = require("games.linden.scenery.traces.paint")
local Materials = require("games.linden.scenery.materials")
local M = {}
local grit, dust, sand, green = 0x6d5943, 0x89765a, 0xcbac78, 0x697443

-- Fold each side of the leaf up from the vein. The narrower half curls in first.
local function leaf(k,x,y,z, dx,dy,dz, width,light,shade)
    local s = width/math.sqrt(dx*dx+dz*dz)
    local u, v, w = x+dx*0.52, y+dy*0.64+width*0.39, z+dz*0.52
    k:tri(x,y,z, u-dz*s,v,w+dx*s, x+dx,y+dy,z+dz,light)
    k:tri(x,y,z, x+dx,y+dy,z+dz, u+dz*s*0.74,v+width*0.27,w-dx*s*0.74,shade)
end

function M.rillenschmutz(k)
    P.stroke(k,0.006,0.033,grit, {-0.62,0, -0.22,0, -0.19,0.025, 0.31,0.025, 0.52,0})
    P.sheet(k,-0.18,0.007,-0.14, 0.024,0.32,dust)
    for i = 1, 5 do P.sheet(k,i*0.074,0.008,0.044, 0.043,0.027,sand,i*41) end
end

function M.kreuzfuge(k)
    P.sheet(k,0,0.005,0, 0.65,0.048,dust)
    P.sheet(k,0,0.006,0.015, 0.046,0.62,grit)
    P.spot(k,0.033,0.007,0.038, 0.125,0.073,green,{1,0.57,1,1.3,1,0.6,0.9})
    leaf(k,0.012,0.007,0.015, 0.079,0.067,0.039, 0.024,0x93a247,green)
    leaf(k,0.012,0.007,0.015, -0.083,0.039,0.025, 0.019,green,0x829342)
    leaf(k,0.012,0.007,0.015, 0.027,0.096,-0.072, 0.023,0xacc05a,green)
end

function M.sandkeil(k)
    k:tri(-0.47,0.006,-0.07, 0.31,0.006,0.12, 0.41,0.006,-0.07, sand)
    k:tri(0.31,0.006,0.12, 0.57,0.006,-0.07, 0.41,0.006,-0.07, dust)
    P.stroke(k,0.008,0.02,grit, {0.52,-0.06, 0.14,-0.03, -0.04,-0.05})
end

function M.moosnaht(k)
    P.stroke(k,0.005,0.031,Materials.soil+0x544d37, {-0.376,0, -0.184,0, -0.143,0.018, 0.363,0.013})
    for i, r in ipairs({0.024,0.049,0.062,0.037,0.051,0.032,0.021}) do
        local x, z = i*0.091-0.372, math.cos(i*2.7)*0.014
        k:post(x,0,z, r,r*0.52,i%3 == 0 and 0x61723c or green,0,6)
        leaf(k,x,r*0.49,z, r*0.6,0.006,r*0.42, r*0.38,0x96a549,0x81904b)
    end
end

function M.splittnest(k)
    P.spot(k,0,0.006,0, 0.28,0.16,grit,{1,0.79,1,0.4,1.5,0.83,0.6,1,0.85})
    for i = 1, 8 do
        k:post(math.sin(i*2.7)*i*0.034,0.007,math.cos(i*2.7)*0.087, 0.019+i*0.003,0.013,
               i%2 == 1 and 0x9b927e or sand,0.011,5)
    end
end

function M.kaugummifleck(k)
    P.spot(k,0,0.006,0, 0.069,0.078,0x806860,{1,0.9,1,1.25,1,0.95})
    P.spot(k,0,0.009,0, 0.058,0.068,0xc7998d,{1,0.8,1,1.25,1,0.85})
    P.stroke(k,0.008,0.013,0xb78d81, {0.035,0, 0.107,0.04, 0.157,0.031})
end

function M.dornriss(k)
    P.stroke(k,0.006,0.024,grit, {-0.47,0.1, -0.26,0.12, -0.16,0, 0.14,0.09, 0.23,-0.1, 0.58,-0.13})
    P.stroke(k,0.006,0.012,grit, {-0.16,0, -0.07,-0.14, -0.11,-0.27})
    P.stroke(k,0.007,0.014,dust, {0.14,0.09, 0.25,0.26, 0.33,0.23})
end

function M.kantenbruch(k)
    k:tri(-0.29,0.005,0, 0.18,0.005,0, -0.048,0.005,-0.047,grit)
    k:tri(0.18,0.005,0, 0.26,0.005,-0.09, -0.048,0.005,-0.047,dust)
    k:tri(0.26,0.005,-0.09, 0.1,0.005,-0.14, -0.048,0.005,-0.047,0xa48d6b)
    k:tri(0.1,0.005,-0.14, -0.092,0.012,-0.094, -0.048,0.005,-0.047,0xc3b89f)
    k:tri(-0.092,0.012,-0.094, -0.29,0.005,0, -0.048,0.005,-0.047,0xb7a784)
    P.stroke(k,0.006,0.014,grit, {-0.092,-0.094, -0.203,-0.119, -0.271,-0.097})
    k:tri(0.024,0,0.054, 0.119,0,0.123, 0.113,0.031,0.067,0xc1b39d)
    k:tri(0.119,0,0.123, 0.218,0,0.083, 0.113,0.031,0.067,0xb6a994)
    k:tri(0.218,0,0.083, 0.136,0,0.017, 0.113,0.031,0.067,0x897760)
    k:tri(0.136,0,0.017, 0.024,0,0.054, 0.113,0.031,0.067,0xa29173)
    k:post(-0.11,0,0.044, 0.032,0.019,0xc1b39d,0.018,4)
end

-- The lifted slab exposes the root where the mortar gave way.
function M.wurzelhub(k)
    k:tri(-0.28,0.006,-0.17, -0.28,0.006,0.18, 0.14,0.029,0.18, Materials.concrete+0xab9b82)
    k:tri(-0.28,0.006,-0.17, 0.14,0.029,0.18, 0.23,0.031,-0.17, Materials.concrete+0xb7a990)
    k:tri(0.14,0,0.18, 0.23,0,-0.17, 0.14,0.029,0.18,grit)
    k:tri(0.23,0,-0.17, 0.23,0.031,-0.17, 0.14,0.029,0.18,grit)
    k:tri(-0.28,0,-0.17, -0.28,0.006,-0.17, 0.23,0.031,-0.17,dust)
    k:tri(-0.28,0,-0.17, 0.23,0.031,-0.17, 0.23,0,-0.17,dust)
    k:tri(-0.28,0,0.18, 0.14,0,0.18, 0.14,0.029,0.18,dust)
    k:tri(-0.28,0,0.18, 0.14,0.029,0.18, -0.28,0.006,0.18,dust)
    k:tri(-0.28,0,-0.17, -0.28,0,0.18, -0.28,0.006,0.18,grit)
    k:tri(-0.28,0,-0.17, -0.28,0.006,0.18, -0.28,0.006,-0.17,grit)
    P.stroke(k,0.006,0.032,green, {0.17,0.16, 0.19,0.04, 0.3,-0.02, 0.37,-0.15})
    k:tube(0.161,0.013,0.083, 0.228,0.012,0.01, 0.013,0.01,5,Materials.bark+0x765030)
    k:tube(0.228,0.012,0.01, 0.307,0.006,-0.047, 0.01,0.004,4,Materials.bark+0x8c633e)
end

function M.rinnenlaub(k)
    P.sheet(k,0,0.005,0, 0.81,0.05,dust)
    leaf(k,-0.347,0.003,0.029, 0.142,0.006,-0.079, 0.048,0xb47835,0x996c39)
    leaf(k,-0.204,0.006,0.008, 0.171,0.011,0.038, 0.039,0xb97f39,0xd4a048)
    leaf(k,0.037,0.004,-0.054, -0.077,0.029,0.113, 0.043,0xba8e43,0x85633c)
    leaf(k,0.173,0.004,0.045, -0.083,0.012,-0.083, 0.047,0xce9941,0xb47835)
    leaf(k,0.323,0.006,-0.02, -0.126,0.018,0.021, 0.029,0x998439,0xb9a149)
end

function M.regenrinne(k)
    P.stroke(k,0.006,0.042,0x786754, {-0.61,0, -0.28,0.016, 0.24,0.014, 0.57,-0.025})
    P.stroke(k,0.008,0.015,0x9f9e84, {-0.33,0.017, 0.14,0.021, 0.38,0.007})
    P.sheet(k,-0.25,0.007,-0.043, 0.21,0.022,green,6)
end

function M.fugenhalm(k)
    P.sheet(k,0,0.006,0, 0.37,0.032,grit)
    leaf(k,-0.049,0.005,0, -0.097,0.043,0.031, 0.019,green,0x879a50)
    leaf(k,-0.042,0.005,0, -0.033,0.097,-0.046, 0.014,0x98a950,green)
    leaf(k,0.004,0.005,0, -0.062,0.141,0.037, 0.023,green,0x8e9b46)
    leaf(k,0.007,0.005,0, 0.021,0.191,-0.031, 0.015,0x9fac56,green)
    leaf(k,0.016,0.005,0, 0.117,0.078,0.029, 0.021,green,0x93a247)
    leaf(k,0.014,0.005,0, 0.086,0.051,-0.041, 0.019,0x9fa85a,green)
end

-- A fallen lime bract carries two nutlets on a forked stalk.
function M.lindenfrucht(k)
    leaf(k,-0.048,0.002,0, 0.154,0.013,-0.027, 0.023,0xd1ae54,0xb99d49)
    k:rod(0.018,0.008,-0.012, -0.076,0.012,0.023, 0.003,0x9a7744,3)
    for s = -1, 1, 2 do
        local x, z = -0.102+s*0.013, 0.046+s*0.017
        k:rod(-0.076,0.012,0.023, x,0.011,z, 0.0025,dust,3)
        k:ball(x,0.011,z, 0.011,s == 1 and 0x806238 or 0x948043)
    end
end

-- One side of the apple has burst. Join the skin and the bruised flesh along the same torn rim.
function M.geplatzter_apfel(k)
    P.spot(k,0.043,0.005,0.033, 0.17,0.101,0x966347,{1,0.61,1.3,1,1.19,1,1.1,0.72,0.94})
    P.spot(k,0.21,0.005,0.093, 0.036,0.024,0xaf7754,{1,0.6,1.16,1,0.84})
    local rim = {{0.095,0.042,0}, {0.081,0.028,0.038}, {0.016,0.043,0.029}, {0.028,0.051,0.081},
                 {-0.039,0.059,0.089}, {-0.092,0.071,0.024}, {-0.072,0.063,-0.052},
                 {-0.022,0.065,-0.092}, {0.058,0.052,-0.073}}
    local start = k.g.smooth and k.g:triangles()
    local x,y,z = unpack(rim[#rim])
    for i, p in ipairs(rim) do
        local u,v,w = unpack(p)
        local skin = i < 5 and 0x9f392a or 0xba4033
        local a,b,c = x*1.09,y*0.51,z*1.09
        local d,e,f = u*1.09,v*0.51,w*1.09
        k:tri(x*0.81,0,z*0.81, a,b,c, d,e,f,skin)
        k:tri(x*0.81,0,z*0.81, d,e,f, u*0.81,0,w*0.81,skin)
        k:tri(a,b,c, x,y,z, u,v,w,skin)
        k:tri(a,b,c, u,v,w, d,e,f,skin)
        k:tri(-0.006,0.038,0, u,v,w, x,y,z, i < 5 and 0xd3a260 or 0xf1d798)
        x,y,z = u,v,w
    end
    if start then k.g:smooth(62,start) end
    k:rod(-0.092,0.071,0.024, -0.133,0.083,0.016, 0.006,grit)
    leaf(k,-0.124,0.081,0.018, -0.053,-0.047,-0.063, 0.029,0x7d913b,0x506339)
    leaf(k,0.089,0.006,0.054, 0.077,0.002,0.036, 0.03,0xb03628,0xe89c53)
    k:ball(0.114,0.005,0.115, 0.009,0x553826,0.005)
end

-- Mortar has washed out against the stone. The flower grows on the damp side of the lip.
function M.sockelkraut(k)
    k:tri(-0.54,0.006,0, -0.26,0.006,0.083, 0.42,0.006,0,grit)
    k:tri(-0.26,0.006,0.083, 0.31,0.006,0.048, 0.42,0.006,0,dust)
    k:tri(-0.54,0.006,0, 0.42,0.006,0, -0.192,0.079,0,0x857556)
    P.spot(k,-0.185,0.008,0.069, 0.154,0.053,0x596136,{1,0.62,1.3,1,1.1,0.84,0.92})
    for i = 0, 6 do
        local a, r = i*2.39, 0.089+i%3*0.032
        leaf(k,-0.18,0.006,0.061, r*math.cos(a),0.032+i*0.012,0.053+0.087*math.sin(a),
             0.032,i%2 == 0 and 0x95a652 or 0x879246,0x506339)
    end
    k:rod(-0.18,0.005,0.058, -0.128,0.164,0.077, 0.005,green)
    k:post(-0.128,0.159,0.077, 0.014,0.021,0xebae39,0.037,8)
    k:post(-0.128,0.18,0.077, 0.023,0.009,0xfada57,0.016,7)
    k:post(0.076,0,0.081, 0.052,0.027,0xbdb099,0.034,5)
    k:post(0.127,0,0.14, 0.026,0.013,0xcabda0,0.014,4)
end

-- One wet edge turns from the laundry plinth onto the paving. Salt collects above the waterline.
local function dampJoint(k)
    local x, h, d = -0.35, 0.012, 0.027
    local plinth, bed = Materials.concrete+0x776d58, Materials.concrete+0x605d46
    for _, edge in ipairs({{-0.24,0.073,0.048},{-0.18,0.061,0.094},{-0.146,0.127,0.086},
                           {-0.03,0.109,0.059},{0.068,0.052,0.103},{0.171,0.116,0.161},
                           {0.227,0.084,0.103},{0.31,0.013,0.022}}) do
        local u, v, w = unpack(edge)
        k:tri(x,0.005,0.005, u,0.005,0.005, u,v,0.005,plinth)
        k:tri(x,0.005,0.005, u,v,0.005, x,h,0.005,plinth)
        k:tri(x,0.005,0.005, x,0.005,d, u,0.005,w,bed)
        k:tri(x,0.005,0.005, u,0.005,w, u,0.005,0.005,bed)
        x, h, d = u, v, w
    end
    k:tri(-0.18,0.061,0.007, -0.146,0.127,0.007, -0.137,0.165,0.007,Materials.plaster+0xbfb597)
    k:tri(-0.146,0.127,0.007, -0.087,0.117,0.007, -0.134,0.139,0.007,Materials.plaster+0xcac1a3)
    leaf(k,0.227,0.005,0.054, 0.065,0.095,-0.032, 0.016,0x899751,green)
    leaf(k,0.227,0.005,0.054, -0.047,0.053,-0.017, 0.021,green,0x829342)
    leaf(k,0.227,0.005,0.054, 0.024,0.017,0.068, 0.019,0x758239,0x526637)
end

-- Press the edge of the casing back against the wall, leaving its rear open.
local function casing(k)
    local x, y = -1, -1
    for _, corner in ipairs({{1,-1},{1,1},{-1,1},{-1,-1}}) do
        local u, v = unpack(corner)
        k:tri(x*0.195,0.268+y*0.1,0, u*0.195,0.268+v*0.1,0, u*0.189,0.268+v*0.094,0.016,0x526862)
        k:tri(x*0.195,0.268+y*0.1,0, u*0.189,0.268+v*0.094,0.016, x*0.189,0.268+y*0.094,0.016,0x526862)
        x, y = u, v
    end
    P.face(k,0,0.268,0.016, 0.378,0.188,0x526862)
end

-- A bent louvre leaves a rusty streak below the missing paint.
function M.sockelluefter(k)
    dampJoint(k)
    k:tri(0.135,0.171,0.008, 0.171,0.032,0.008, 0.179,0.171,0.008,0x90472b)
    casing(k)
    P.face(k,0,0.268,0.018, 0.328,0.162,0x252e2d)
    for i = 0, 3 do
        local y = 0.34-i*0.04
        local lip, drop = y-0.026, i == 3 and 0.019 or 0
        k:tri(-0.164,y,0.018, -0.164,lip,0.043, 0.092,lip,0.043,0x73847a)
        k:tri(-0.164,y,0.018, 0.092,lip,0.043, 0.164,y,0.018,0x73847a)
        k:tri(0.092,lip,0.043, 0.164,lip-drop,0.043+drop, 0.164,y,0.018,drop > 0 and 0x975339 or 0x73847a)
        k:tri(-0.164,lip,0.043, -0.164,lip-0.005,0.041, 0.092,lip-0.005,0.041,0x46534b)
        k:tri(-0.164,lip,0.043, 0.092,lip-0.005,0.041, 0.092,lip,0.043,0x46534b)
        k:tri(0.092,lip,0.043, 0.092,lip-0.005,0.041, 0.164,lip-drop-0.005,0.041+drop,0x46534b)
        k:tri(0.092,lip,0.043, 0.164,lip-drop-0.005,0.041+drop, 0.164,lip-drop,0.043+drop,0x46534b)
    end
    for s = -1, 1, 2 do
        P.face(k,s*0.179,0.343,0.018, 0.014,0.014,0x273333,45)
        P.face(k,s*0.179,0.192,0.018, 0.014,0.014,0x413b32,45)
        P.face(k,s*0.179,0.343,0.0195, 0.012,0.003,0xa9aea2,17+s*36)
        P.face(k,s*0.179,0.192,0.0195, 0.012,0.003,0x908278,62-s*31)
    end
    k:tri(0.108,0.174,0.019, 0.18,0.174,0.019, 0.168,0.183,0.019,0xab653f)
end

function M.zigarettenrest(k)
    k:rod(-0.043,0.01,0, -0.005,0.01,0, 0.01,0xc3905e)
    k:rod(-0.005,0.01,0, 0.034,0.01,0.015, 0.01,0xded1b6)
    k:rod(0.034,0.01,0.015, 0.045,0.01,0.019, 0.009,0x443832)
    P.spot(k,0.066,0.005,0.018, 0.042,0.029,0x736b60,{1,0.47,1.4,1.1,1,0.7})
end

return M
