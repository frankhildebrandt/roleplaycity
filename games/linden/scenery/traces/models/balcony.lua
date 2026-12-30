local bevel = require("games.linden.scenery.city.bevel")
local P = require("games.linden.scenery.traces.paint")
local Parts = require("games.linden.scenery.traces.parts")
local C = require("games.linden.scenery.traces.palette")
local M = {}

function M.waeschestaender(k)
    for s = -1, 1, 2 do
        for t = -1, 1, 2 do
            k:rod(s*0.491,0.011,t*0.194, s*0.491,0.912,-t*0.194, 0.012,C.zinc,4)
        end
        k:box(s*0.491,0.912,0, 0.036,0.029,0.419,C.tin)
    end
    for i = -1, 1 do k:rod(-0.49,0.913,i*0.164, 0.49,0.913,i*0.164, 0.009,C.zinc,4) end
    k:box(-0.214,0.687,0.164, 0.384,0.473,0.034,C.coral)
    for s = -1, 1, 2 do
        k:box(0.244+s*0.075,0.803,0.164, 0.099,0.244,0.029,C.navy)
        k:box(0.222+s*0.082,0.645,0, 0.133,0.561,0.026,C.blue)
    end
    P.face(k,-0.214,0.505,0.183, 0.384,0.037,C.cream)
end

function M.kaffeetisch(k)
    k:post(0,0,0, 0.193,0.039,C.iron,0.143)
    k:post(0,0.039,0, 0.026,0.617,C.iron)
    k:post(0,0.656,0, 0.247,0.044,C.wood,0.247,11)
end

function M.klappstuhl(k)
    for s = -1, 1, 2 do
        k:rod(s*0.172,0.012,-0.209,s*0.172,0.437,0.194,0.016,C.iron,6)
        k:rod(s*0.151,0.239,0.006,s*0.224,0.239,0.006,0.012,C.zinc,6)
        k:box(s*0.183,0.422,0,0.028,0.027,0.368,C.iron)
        k:rod(s*0.203,0.012,0.209, s*0.203,0.437,-0.17, 0.016,C.iron)
        k:rod(s*0.203,0.437,-0.17, s*0.203,0.872,-0.219, 0.016,C.iron)
    end
    for i = -1, 1 do bevel(k,0,0.453,0.125*i,0.427,0.037,0.114,C.teal,0.005) end
    for i = 0, 1 do bevel(k,0,0.702+0.129*i,-0.179-i*0.016,0.431,0.109,0.034,C.mint,0.005) end
end

function M.liegekissen(k)
    k:box(0,0.053,0, 0.411,0.106,0.361,C.rose)
    for i = -2, 2 do P.sheet(k,i*0.076,0.107,0, 0.031,0.36,C.cream) end
    for s = -1, 1, 2 do k:post(s*0.076,0.107,0, 0.022,0.008,C.coral,0.022,6) end
end

function M.fernglas(k)
    k:box(0,0.049,0, 0.139,0.05,0.087,C.iron)
    for s = -1, 1, 2 do
        k:tube(s*0.049,0.046,-0.116, s*0.049,0.046,0.067, 0.026,0.046,8,C.navy)
        k:rod(s*0.049,0.046,0.067, s*0.049,0.046,0.078, 0.033,C.blue,8)
    end
    k:rod(0,0.079,-0.041, 0,0.079,0.017, 0.016,C.coal,6)
end

function M.laternenhaus(k)
    k:box(0,0.034,0, 0.216,0.068,0.216,C.navy)
    k:post(0,0.068,0, 0.059,0.139,C.cream)
    k:post(0,0.207,0, 0.007,0.019,C.oak,0.006,4)
    for s = -1, 1, 2 do
        for t = -1, 1, 2 do k:box(s*0.097,0.209,t*0.097, 0.021,0.282,0.021,C.navy) end
    end
    k:box(0,0.373,0, 0.238,0.046,0.238,C.navy)
    Parts.handle(k,0,0.396,0,0.108,0.097,0.008,C.ochre)
end

function M.zitronenbaum(k)
    Parts.pot(k,0,0,0, 0.169,0.311,C.blue)
    k:post(0,0.317,0, 0.024,0.499,C.oak,0.018,5)
    k:ball(0,0.864,0,0.241,0x557747,0.197)
    for i = -1, 1 do
        k:ball(i*0.14,0.831+i%2*0.107,0.147,0.079,0x779044,0.116)
        k:ball(i*0.139,0.761+i%2*0.107,0.21,0.043,C.yellow,0.055)
    end
end

function M.balkonkasten(k)
    Parts.tray(k,0,0,0, 0.821,0.183,0.219,C.red)
    k:box(0,0.079,0, 0.779,0.116,0.177,C.earth)
    for i = -2, 2 do
        k:ball(i*0.154,0.209,0, 0.123,C.moss,0.109)
        k:ball(i*0.152,0.287,i%2*0.11-0.037, 0.066,i == 0 and C.cream or C.coral,0.064)
    end
end

function M.tomatenstab(k)
    Parts.pot(k,0,0,0, 0.147,0.267,C.clay)
    k:post(0,0.267,-0.05, 0.016,0.983,C.pine,0.013,5)
    k:rod(0,0.268,0, 0.052,1.121,0, 0.015,C.moss)
    for i = 1, 4 do
        local x,y = i%2*0.201-0.073,i*0.171+0.364
        k:rod(0.03,y-0.051,0, x,y,0.017, 0.017,C.moss,4)
        k:ball(x,y,0.021, 0.091,0x647b3d,0.046)
        k:ball(x,y-0.053,0.073, 0.047,i == 4 and C.ochre or C.red)
    end
end

function M.teppichstange(k)
    for s = -1, 1, 2 do
        k:box(s*0.369,0.017,0, 0.062,0.034,0.304,C.oak)
        k:post(s*0.369,0.033,0, 0.021,1.009,C.pine,0.021,5)
    end
    k:rod(-0.409,1.022,0, 0.409,1.022,0, 0.024,C.wood)
    k:box(0,0.703,0, 0.583,0.693,0.062,C.navy)
    for i = -1, 1 do P.face(k,0,0.661+i*0.18,0.033, 0.127,0.127,C.ochre,45) end
    for s = -1, 1, 2 do P.face(k,s*0.221,0.703,0.033, 0.032,0.688,C.cream) end
end

function M.wollkorb(k)
    k:post(0,0,0, 0.147,0.196,C.rope,0.198,9)
    k:post(0,0.196,0, 0.207,0.028,C.pine,0.201,9)
    k:box(0,0.226,0, 0.289,0.069,0.246,C.paper,12)
    k:box(0,0.288,0, 0.268,0.055,0.22,C.blue,-9)
    k:box(0.047,0.251,0.187, 0.139,0.173,0.039,C.blue)
    k:box(0.047,0.314,0.125, 0.139,0.046,0.129,C.blue)
end

function M.wecker(k)
    for s = -1, 1, 2 do
        k:box(s*0.049,0.026,0, 0.022,0.052,0.055,C.iron)
        k:ball(s*0.052,0.179,0,0.039,C.coral,0.027)
    end
    k:rod(0,0.104,-0.039, 0,0.104,0.039, 0.084,C.red,12)
    k:rod(0,0.104,0.039, 0,0.104,0.043, 0.068,C.cream,12)
    P.face(k,0.019,0.117,0.045, 0.052,0.008,C.iron,34)
    P.face(k,-0.014,0.129,0.046, 0.009,0.062,C.iron,29)
end

function M.drahtstuhl(k)
    for s = -1, 1, 2 do
        k:cord(0.014,C.cream,{s*0.169,0.429,-0.177, s*0.169,0.014,-0.162,
               s*0.169,0.014,0.177, s*0.169,0.429,0.177})
    end
    bevel(k,0,0.444,0,0.401,0.03,0.394,C.yellow,0.018,0.008,true)
    for s=-1,1,2 do
        k:rod(-0.169,0.422,s*0.176,0.169,0.422,s*0.176,0.013,C.cream,6)
        k:rod(-0.18,0.671+s*0.074,-0.183,0.18,0.671+s*0.074,-0.183,0.008,C.cream,6)
    end
    Parts.handle(k,0,0.445,-0.173,0.371,0.374,0.017,C.cream)
    for i = -2, 2 do k:rod(i*0.063,0.45,-0.173, i*0.063,0.82,-0.173, 0.009,C.cream,4) end
end

return M
