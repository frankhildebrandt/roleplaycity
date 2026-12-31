local Frame = require("games.linden.scenery.city.frame")
local M = require("games.linden.scenery.materials")
local paving = require("games.linden.island.streets.sections").full
local origin = {x = 0, z = 0}
local iron, patina = M.iron + 0x36595b, M.iron + 0x53796e
local bronze = M.lacquer + 0xb28152

-- A chamfered flange sits in the brick strip, with a hex nut clear of the casting at each corner.
local function flange(k)
    k:bevel(0,paving+0.02,0, 0.358,0.05,0.358,M.iron+0x263e42,0.02,0.01)
    for s = -1, 1, 2 do
        k:joint(s*0.175,paving+0.001,0, 0.008,0.309,0.53)
        k:joint(0,paving+0.001,s*0.175, 0.309,0.008,0.53)
        for t = -1, 1, 2 do
            k:post(s*0.139,paving+0.042,t*0.139, 0.016,0.021,M.iron+0x897a60,0.015,6)
        end
    end
end

-- Follow the flat faces between the ten ribs, just clear of the paint.
local function surface(y)
    return (0.173 - (y-0.147)*0.038/0.348)*math.cos(math.pi/10) + 0.0015
end

-- Rain picks up the exposed metal under the rolled shoulder and trails down the socket.
local function scuffs(k, side)
    for i, angle in ipairs({18, 126, 198, 306}) do
        local face = k:at(0,0,0,angle)
        local x = side*(i%3-1)*0.014
        local y = 0.424 - (i*3+side)%5*0.017
        face:tri(x-0.005,0.443,surface(0.443), x+0.002,y,surface(y), x+0.004,0.442,surface(0.442),0x714b38)
        face:tri(x-0.015,0.45,surface(0.45), x+0.006,0.444,surface(0.444), x+0.011,0.455,surface(0.455),0xb3875e)
    end
end

-- Clip the flared glass of Props.lamp between a bronze seat and the drip edge of the roof.
local function cage(k)
    k:post(0,4.005,0, 0.306,0.051,bronze,0.253,8)
    k:post(0,4.534,0, 0.362,0.056,patina,0.433,8)
    for s = -1, 1, 2 do
        k:rod(0.224*s,4.045,0, 0.352*s,4.566,0, 0.018,iron,3)
        k:rod(0,4.045,0.224*s, 0,4.566,0.352*s, 0.018,iron,3)
    end
end

-- Sleeve the original conical base. The bronze shoulder closes around the eight-sided shaft.
return function(g, x, z)
    local k = Frame.new(g, origin, {x=x, y=0, z=z, yaw=0}, 0)
    flange(k)
    k:post(0,0.147,0, 0.173,0.348,iron,0.135,10)
    k:post(0,0.459,0, 0.154,0.065,patina,0.146,8)
    k:post(0,0.519,0, 0.15,0.052,bronze,0.091,8)
    scuffs(k,x < 0 and -1 or 1)
    cage(k)
end
