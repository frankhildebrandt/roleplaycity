local M = require("games.linden.scenery.materials")
local glass, steel, bronze = M.lacquer+0x101b23, M.lacquer+0x98a0a0, M.lacquer+0xb1976c
local walnut, limestone = M.planks+0x785038, M.concrete+0xb5ab9c
local graphite, ivory, amber = 0x22292c, 0x01ffe6be, 0x01ffb44d

-- The two doors slide into separate pockets behind the bronze returns.
local function landing(b,mark)
    local height = b.floor==3 and 3.28 or b.floor==4 and 4.5 or 4.25
    local h = height-2.45
    for s=-1,1,2 do
        b:wall(1.55*s,height/2,22.06,0.12,height,3.84,limestone)
        b:solid(1.2*s,1.225,20,0.8,2.45,0.28)
        b:box(1.25*s,1.225,20,0.9,2.45,0.31,graphite)
        b:box(1.35*s,height/2,19.812,0.7,height,0.082,limestone)
        b:box(0.907*s,1.32,19.813,0.21,2.64,0.134,bronze)
        b:box(0.84*s,1.254,19.743,0.022,2.508,0.018,steel)
        b:box(1.205*s,1.225,20.164,0.8,2.45,0.042,steel)
        b:box(1.351*s,0.088,19.76,0.696,0.176,0.044,graphite)
        b:box(1.67*s,height/2,19.98,0.078,height,0.428,graphite)
        b:box(1.597*s,0.088,22.08,0.055,0.176,3.78,graphite)
    end
    b:wall(0,height/2,23.96,3.2,height,0.14,limestone)
    b:box(0,0.088,24.034,3.24,0.176,0.034,graphite)
    b:wall(0,2.45+h/2,20,3.32,h,0.3,graphite)
    b:box(0,2.545,19.814,2.0,0.21,0.14,bronze)
    b:box(0,2.464,19.743,1.65,0.027,0.018,ivory)
    b:box(0,2.91,19.815,2.01,0.512,0.08,glass)
    b:box(0,3.17,19.802,2.0,0.019,0.084,bronze)
    b:box(0,(height+3.18)/2,19.816,2.0,height-3.18,0.077,limestone)
    b:sign(mark,0,2.91,19.749,0.305,180,0xffcb71)
    b:box(0,0.008,20,1.6,0.016,0.43,steel)
    for i=-1,1 do b:box(0,0.017,20+i*0.074,1.6,0.006,0.017,graphite) end
    b:light(0,2.38,19.29,2.25,0xffe6be,0.68)
end

-- Keep only the available directions on the bottom and roof landings.
local function callPlate(b)
    local x = -1.2
    b:box(x,1.29,19.755,0.227,0.69,0.055,steel)
    b:box(x,1.29,19.721,0.189,0.649,0.018,glass)
    for s=-1,1,2 do
        if not (b.floor==3 and s>0 or b.floor==4 and s<0) then
            local y = ((b.floor==3 or b.floor==4) and 1.28 or 1.28+0.089*s)
            b:box(x,y,19.71,0.119,0.119,0.014,amber)
            b:box(x,y,19.7,0.108,0.108,0.017,graphite)
            for i=-1,1 do
                b:box(x+i*0.018,y+s*(0.012-math.abs(i)*0.018),19.69,0.022,0.023,0.006,ivory)
            end
        end
    end
end

local function cabin(b)
    b:wall(0,3.2,22,3.34,0.15,4.16,graphite)
    b:box(0,3.063,22,2.88,0.14,3.77,bronze)
    b:box(0,2.989,22,2.64,0.042,3.46,ivory)
    b:box(0,2.96,22,2.37,0.057,3.17,graphite)
    b:box(0,2.927,22,2.28,0.024,3.08,0xe7ded1)
    b:box(0,0.007,22,2.97,0.014,3.73,M.concrete+0x4c4946)
    b:box(0,0.016,22,2.54,0.008,3.32,bronze)
    b:box(0,0.022,22,2.48,0.007,3.26,M.concrete+0xa19788)
    for s=-1,1,2 do
        b:box(1.458*s,1.54,22,0.079,3.04,3.82,graphite)
        for i=-1,1 do
            b:box(1.413*s,1.57,22+1.23*i,0.027,2.79,1.211,walnut)
            b:box(1.382*s,0.947,22+1.23*i,0.12,0.086,0.045,bronze)
            b:post(1.04*i,2.9,22+1.22*s,0.12,0.02,ivory,nil,12)
        end
        b:box(1.33*s,0.979,22,0.053,0.056,3.26,steel)
        b:box(1.412*s,0.109,22,0.04,0.136,3.8,bronze)
        b:box(1.399*s,2.51,22,0.034,0.018,3.746,bronze)
        b:box(1.363*s,1.526,23.788,0.062,2.835,0.035,ivory)
    end
    b:box(0,1.55,23.843,2.82,3.02,0.082,walnut)
    b:box(0,0.105,23.797,2.79,0.154,0.027,bronze)
    b:light(0,2.69,22,4.22,0xffedcd,1.06)
end

-- Inlaid buttons mirror the order of the floor selector. The selected floor remains lit.
local function panel(b,lift)
    b:box(0,1.534,23.787,2.71,1.812,0.052,bronze)
    b:box(0,1.534,23.758,2.66,1.762,0.026,0x172532)
    for i,n in ipairs(lift.order) do
        local y = 1.534+(4-i)*0.232
        local active = n==b.floor
        b:sign(lift.names[n]:match("^.%s+(.+)$"),-0.127,y,23.726,0.103,180,active and 0xffc15c or 0xe9f0e9)
        b:box(1.067,y,23.732,0.162,0.161,0.035,active and amber or steel)
        b:box(1.067,y,23.711,0.141,0.14,0.025,graphite)
        b:sign(lift.names[n]:sub(1,1),1.067,y,23.689,0.078,180,active and 0xffcb71 or 0xf2f1e8)
    end
end

return function(b,lift)
    landing(b,lift.names[b.floor]:sub(1,1))
    callPlate(b)
    cabin(b)
    panel(b,lift)
end
