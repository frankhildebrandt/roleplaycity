local P = require("games.linden.klint.motors.highside.palette")
local Tools = {}

-- All tools hang flat against a board, seen from +Z. X and Y name their middle.
function Tools.spanner(k,x,y,length)
    local r = length*0.075
    k:box(x,y,0.014,r*0.75,length*0.8,0.01,P.chrome)
    k:loop(x,y-length*0.42,0.014,r,r,r*0.42,P.chrome,true,8)
    for s=-1,1,2 do k:box(x+s*r*0.72,y+length*0.45,0.014,r*0.62,length*0.13,0.012,P.chrome) end
    k:box(x,y+length*0.39,0.014,r*2,length*0.05,0.012,P.chrome)
end

function Tools.driver(k,x,y,length)
    k:rod(x,y,0.022,x,y-length*0.58,0.022,0.0045,P.chrome,6)
    k:tube(x,y+length*0.4,0.022,x,y,0.022,0.017,0.013,8,P.ink)
    k:rod(x,y+length*0.38,0.022,x,y+length*0.42,0.022,0.0175,P.black,8)
end

function Tools.hammer(k,x,y,length)
    k:tube(x,y-length*0.5,0.03,x,y+length*0.42,0.03,0.016,0.011,8,0xa9713f)
    k:box(x,y+length*0.43,0.03,0.12,0.042,0.036,P.iron)
    k:rod(x+0.06,y+length*0.43,0.03,x+0.082,y+length*0.43,0.03,0.023,P.steel,8)
    k:box(x-0.075,y+length*0.43,0.03,0.035,0.016,0.034,P.steel)
end

function Tools.pliers(k,x,y,length)
    for s=-1,1,2 do
        k:cord(0.009,P.ink,{x+s*0.032,y-length*0.5,0.02,x+s*0.03,y-length*0.2,0.02,x-s*0.004,y+length*0.16,0.02})
        k:rod(x-s*0.004,y+length*0.16,0.02,x-s*0.008,y+length*0.42,0.02,0.009,P.steel,6)
    end
    k:rod(x,y+length*0.16,0.012,x,y+length*0.16,0.034,0.014,P.chrome,10)
end

function Tools.ratchet(k,x,y,length)
    k:rod(x,y-length*0.5,0.02,x,y-length*0.1,0.02,0.014,P.black,8)
    k:rod(x,y-length*0.1,0.02,x,y+length*0.4,0.02,0.008,P.chrome,8)
    k:rod(x,y+length*0.45,0.008,x,y+length*0.45,0.034,0.026,P.chrome,12)
end

-- A chain whip: a flat bar with a length of chain folded beside it.
function Tools.whip(k,x,y,length)
    k:box(x,y,0.014,0.022,length,0.01,P.iron)
    for i=0,11 do k:box(x+0.03+(i%2)*0.004,y+length*0.45-i*0.022,0.016,0.012,0.018,0.012,P.steel) end
end

-- Painted silhouettes as rectangles in X, Y, width and height. All values are shares of the length.
local shadows = {
    spanner = {{0,0,0.1,0.8},{0,-0.42,0.27,0.27},{0,0.44,0.25,0.2}},
    hammer = {{0,-0.05,0.13,0.95},{0,0.43,0.52,0.17}},
    ratchet = {{0,-0.3,0.13,0.45},{0,0.1,0.09,0.7},{0,0.45,0.2,0.2}},
    whip = {{0,0,0.1,1.04}},
}

-- A tool that is out leaves nothing but its silhouette.
function Tools.hang(k,name,x,y,length,out)
    for i,p in ipairs(shadows[name] or {}) do
        k:box(x+p[1]*length,y+p[2]*length,0.001*i,p[3]*length,p[4]*length,0.002,P.ink)
    end
    if not out then Tools[name](k,x,y,length) end
end

return Tools
