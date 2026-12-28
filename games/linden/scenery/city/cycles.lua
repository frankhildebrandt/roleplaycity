local C = require("games.linden.scenery.traces.palette")
local Cycles = {}
local paint = {C.teal, C.red, C.blue, C.ochre, C.mint}

-- A two-sided octagonal ribbon keeps the wheel open in the middle distance.
local function rim(k, x)
    local u, v = 0.354, 0
    for i = 1, 8 do
        local a = i*math.pi/4
        local p, q = 0.354*math.cos(a), 0.354*math.sin(a)
        local left, top = x+u*0.815, 0.35+v*0.815
        local right, low = x+p*0.815, 0.35+q*0.815
        k:tri(x+u,0.35+v,0, x+p,0.35+q,0, right,low,0, C.coal)
        k:tri(x+u,0.35+v,0, right,low,0, left,top,0, C.coal)
        k:tri(x+u,0.35+v,0, right,low,0, x+p,0.35+q,0, C.coal)
        k:tri(x+u,0.35+v,0, left,top,0, right,low,0, C.coal)
        u, v = p, q
    end
end

-- Thin spokes leave daylight between the tyres and the frame.
local function wheel(k, x)
    if k.detail > 0 then return rim(k, x) end
    k:loop(x,0.35,0, 0.321,0.321,0.033,C.coal,true,14)
    for i = 1, 10 do
        local a = i*math.pi/5
        local u, v = 0.32*math.cos(a), 0.32*math.sin(a)
        k:tri(x,0.35,0, x+u,0.35+v,0, x+u-v*0.053,0.35+v+u*0.053,0,C.zinc)
        k:tri(x,0.35,0, x+u-v*0.053,0.35+v+u*0.053,0, x+u,0.35+v,0,C.zinc)
    end
end

local function bicycle(k, color, basket)
    wheel(k,-0.52)
    wheel(k,0.52)
    k:cord(0.029,color,{-0.52,0.35,0, -0.22,0.78,0, -0.08,0.32,0, 0.37,0.68,0, 0.52,0.35,0})
    k:rod(-0.52,0.35,0, -0.08,0.32,0, 0.03,C.coal)
    k:rod(0.4,0.61,0, 0.27,1.08,0, 0.026,C.zinc)
    k:rod(0.27,1.08,-0.26, 0.27,1.08,0.26, 0.028,C.coal)
    k:box(-0.24,0.84,0, 0.24,0.078,0.19,C.oak)
    if k.detail > 0 then return end
    k:rod(-0.22,0.78,0, 0.32,0.82,0, 0.024,color)
    k:rod(-0.08,0.32,-0.04, -0.08,0.32,0.04, 0.106,C.iron,8)
    k:box(-0.06,0.19,0.096, 0.107,0.029,0.182,C.coal)
    k:rod(-0.08,0.32,0.061, -0.06,0.19,0.061, 0.017,C.zinc)
    k:box(-0.55,0.747,0, 0.41,0.045,0.18,C.coal)
    k:box(-0.746,0.715,0, 0.056,0.067,0.117,C.red)
    if basket then
        k:box(0.51,0.886,0, 0.31,0.195,0.33,C.rope)
        k:box(0.51,0.981,0, 0.335,0.036,0.351,C.wood)
        k:box(0.51,0.999,0, 0.277,0.01,0.299,C.oak)
    end
end

function Cycles.single(k, item)
    if k.detail > 1 then return end
    bicycle(k, paint[item.seed%#paint+1], true)
    k:rod(-0.122,0.319,0, -0.216,-0.032,0.214, 0.016,C.iron)
end

function Cycles.rack(k, item)
    if k.detail > 1 then return end
    for i = -1, 1 do
        local x = i*0.85
        k:box(x,0.838,0, 0.067,0.071,1.22,C.iron)
        for s = -1, 1, 2 do k:box(x,0.39,s*0.58, 0.067,0.91,0.067,C.iron) end
        if i ~= item.seed%3-1 then
            bicycle(k:at(x+0.09,0,0,i == 0 and 90 or -90),paint[(item.seed+i)%#paint+1],i == 1)
        end
    end
end

return Cycles
