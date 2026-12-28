local P = require("games.linden.scenery.traces.paint")
local C = require("games.linden.scenery.traces.palette")
local M = {}

function M.aschenbecher(k)
    k:post(0,0,0, 0.074,0.038,0x3f665e,0.096,10)
    k:post(0,0.038,0, 0.081,0.002,0x4a4240,0.081,10)
    k:loop(0,0.043,0, 0.09,0.09,0.008,C.mint)
    for i = 1, 3 do
        local x, z = (i-2)*0.024,(i%2-0.5)*0.043
        k:rod(x-0.016,0.045,z, x+0.009,0.045,z+0.013, 0.005,C.cream)
        k:rod(x+0.009,0.045,z+0.013, x+0.021,0.045,z+0.019, 0.005,C.ochre)
    end
end

function M.kippenschachtel(k)
    k:box(0,0.013,0, 0.062,0.026,0.083,C.cream)
    P.sheet(k,0,0.027,0.014, 0.061,0.053,0x85354a)
    P.sheet(k,0,0.028,0.011, 0.029,0.006,C.cream)
    k:box(-0.005,0.013,-0.058, 0.065,0.026,0.018,0x85354a,-22)
    for i = -1, 1 do k:rod(i*0.015,0.017,-0.056, i*0.015,0.017,-0.041, 0.005,C.ochre) end
end

function M.sturmfeuerzeug(k)
    k:box(0,0.009,0, 0.041,0.018,0.049,C.zinc)
    k:box(0,0.009,-0.034, 0.019,0.014,0.019,C.tin)
    k:rod(-0.015,0.009,-0.028, -0.007,0.009,-0.028, 0.009,C.coal,6)
    k:box(-0.031,0.009,-0.025, 0.022,0.018,0.042,C.iron,32)
    for i = -1, 1 do P.sheet(k,0.005*i,0.017,-0.034, 0.003,0.003,C.iron) end
    P.sheet(k,0,0.019,0.002, 0.018,0.018,C.red,45)
end

function M.wuerfelrunde(k)
    k:post(-0.033,0,0, 0.043,0.087,0x764333,0.051,9)
    k:post(-0.033,0.087,0, 0.052,0.009,C.oak,0.052,9)
    k:post(-0.033,0.096,0, 0.046,0.002,0x372b2a,0.046,9)
    for i = 1, 3 do
        local x, z = 0.047+(i%2)*0.031,i*0.031-0.056
        k:box(x,0.012,z, 0.024,0.024,0.024,C.cream)
        for j = 1, i do
            local d = (j-(i+1)/2)*0.007
            P.sheet(k,x+d,0.025,z+d, 0.004,0.004,C.coal)
        end
    end
end

function M.bierkranz(k)
    for i = 1, 8 do
        local a = i*math.pi/5
        P.sheet(k,0.049*math.cos(a),0.003,0.049*math.sin(a), 0.032,0.007,0xaa7744,90-i*36)
    end
    P.spot(k,0.049,0.004,-0.019, 0.028,0.017,0x996c49,{0.7,1,1.3,1,1.16,0.8,1})
    P.sheet(k,0.124,0.003,-0.01, 0.069,0.033,C.cream,-26)
    P.sheet(k,0.119,0.004,-0.013, 0.042,0.009,C.violet,-26)
end

function M.rumflasche(k)
    k:box(-0.048,0.089,0, 0.112,0.178,0.079,0x5c332b)
    k:post(-0.048,0.178,0, 0.041,0.041,0x80462d,0.019)
    k:post(-0.048,0.219,0, 0.019,0.071,0x663525)
    k:post(-0.048,0.29,0, 0.024,0.013,C.ochre)
    P.face(k,-0.048,0.081,0.041, 0.092,0.092,0x231e2a)
    P.face(k,-0.048,0.081,0.043, 0.035,0.035,C.ochre,45)
    k:post(0.081,0,0.013, 0.032,0.065,0x938776,0.039)
    k:post(0.081,0.065,0.013, 0.035,0.001,0x9a522a)
    k:post(0.056,0,-0.069, 0.019,0.031,C.rope)
end

function M.spruehdose(k)
    k:post(0,0,0, 0.037,0.009,C.zinc)
    k:post(0,0.009,0, 0.037,0.169,0x272331)
    k:post(0,0.178,0, 0.037,0.022,0xcb334c,0.018)
    k:post(0,0.2,0, 0.011,0.017,C.cream)
    for i = -1, 1 do P.face(k,0,0.092+i*0.025,0.038, 0.057,0.012,C.rose,19) end
    k:post(0.093,0,0.031, 0.04,0.058,0xcb334c)
    k:post(0.093,0.058,0.031, 0.034,0.002,0x592734)
end

return M
