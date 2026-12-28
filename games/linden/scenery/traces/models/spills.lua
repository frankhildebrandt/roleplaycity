local P = require("games.linden.scenery.traces.paint")
local M = {}
local oil, wet, mud, chalk = 0x484542, 0x655f57, 0x89654b, 0xdcd3bc

function M.oelhaut(k)
    P.spot(k,0,0.005,0, 0.62,0.39,oil,{1,0.7,1.1,0.84,0.93,0.68,1.19,1,0.73,1,1.16,0.8})
    P.spot(k,-0.16,0.007,-0.03, 0.31,0.206,0x514b54,{1,0.68,1.1,0.73,1,1.09,0.94})
    P.stroke(k,0.008,0.042,0x526463, {-0.33,0.09, -0.07,0.14, 0.02,0.1, 0.35,0.03})
    P.spot(k,0.71,0.005,-0.08, 0.073,0.052,oil,{1,0.86,1,0.82,1,0.9})
end

function M.tropfspur(k)
    for i = 1, 6 do
        local r = 0.107-i*0.012
        P.spot(k,i*i*0.034-0.64,0.005,math.cos(i*2)*0.092, r,r*0.85,oil,{1,0.87,1,0.76,1,0.83})
    end
end

function M.fassabdruck(k)
    for i = 1, 15 do
        local a = i * math.pi/9
        P.sheet(k,math.cos(a)*0.308,0.006,math.sin(a)*0.308, 0.116,0.03+i%3*0.012,0x8c5138,90-math.deg(a))
    end
    P.spot(k,0.11,0.006,-0.22, 0.09,0.064,0x975e43,{1,0.7,0.81,1.3,1,0.9})
end

function M.kaffeelache(k)
    P.spot(k,-0.073,0.005,-0.012, 0.206,0.138,0x996c49,{1.42,0.81,1,1.17,0.92,1.11,1,0.71,0.98,1.07,0.97})
    P.spot(k,-0.073,0.006,-0.012, 0.189,0.122,0xa67953,{1.42,0.8,1,1.12,0.93,1.1,1,0.71,0.98,1.07,0.97})
    P.spot(k,0.147,0.006,0.048, 0.10,0.044,0x996c49,{1.47,1.1,0.9,1.36,1,0.93,1,0.96})
    for i = 1, 4 do
        local r = 0.036-i*0.006
        P.spot(k,0.213+0.046*i,0.007,0.036+0.061*math.sin(i*2), r,r,0x956546,{1,0.79,1,1,0.83,0.91})
    end
    P.sheet(k,-0.132,0.008,0.046, 0.093,0.009,0xc79969,-12)
end

function M.salzausbluehung(k)
    P.stroke(k,0.006,0.091,0xcac1ae, {-0.74,0, -0.36,0.12, -0.17,0.03, 0.14,0.07, 0.4,-0.08, 0.68,-0.03})
    for i = -5, 5 do
        P.sheet(k,i*0.128,0.008,math.sin(i)*0.049, 0.038+i%3*0.023,0.032,chalk,27*i)
    end
end

function M.fussspur(k)
    for s = -1, 1, 2 do
        local x, z = s*0.093, s*0.224
        P.sheet(k,x,0.005,z+0.101, 0.101,0.071,mud,s*7)
        for i = 0, 3 do
            P.sheet(k,x-s*i*0.006,0.005,z-i*0.034, 0.119-i*i*0.004,0.02,mud,s*13)
        end
    end
end

function M.reifenbogen(k)
    for i = -3, 3 do
        local x, z = i*0.192, i*i*0.014
        P.sheet(k,x,0.005,z, 0.17,0.045,wet,-i*8)
        P.sheet(k,x,0.005,z-0.106, 0.154,0.025,0x847968,-i*8)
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
    P.stroke(k,0.009,0.031,0x94704d, {0.43,0.1, 0.13,0.06, -0.37,0.079})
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
    P.stroke(k,0.007,0.025,0x256264, {0.17,0.062, 0.29,0.072, 0.38,0.11})
end

function M.kettenfett(k)
    for i = 0, 7 do
        P.sheet(k,i*0.09-0.3,0.005,(i%2)*0.032, 0.061,0.077,oil,34)
        P.sheet(k,i*0.09-0.3,0.006,-0.043, 0.037,0.021,wet,-18)
    end
end

return M
