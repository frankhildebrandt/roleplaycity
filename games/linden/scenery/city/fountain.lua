-- The ship fountain on Alter Markt: a bronze sail above a round pool, with four jets from the foot of the mast.
local M = require("games.linden.scenery.materials")
local Water = require("games.linden.scenery.fountains.water")
local Fountain = {}
local bronze, verdigris, gold = 0x315e5c, 0x569689, 0xda9d46
local stone, rim = M.concrete+0x9f846e, M.concrete+0xd3c0a3
local water = 0x03468189
local pool, spout, reach = 0.545, 1.66, 0.29

local function basin(k)
    k:post(0,-0.091,0, 2.441,0.313,stone,2.38,16)
    k:post(0,0.218,0, 2.301,0.298,0x645249,2.30,16)
    k:post(0,0.509,0, 2.241,0.036,water,2.241,16)
    if k.detail > 1 then return end
    for i = 1, 16 do
        local a = i*math.pi/8
        local x, z = math.sin(a), math.cos(a)
        k:box(x*2.186,0.443,z*2.186, 0.861,0.482,0.297,i%3 == 2 and stone or rim,i*22.5)
        k:box(x*2.18,0.682,z*2.18, 0.854,0.098,0.369,rim,i*22.5)
        if k.detail == 0 then
            k:box(x*2.384,0.153,z*2.384, 0.119,0.155,0.135,bronze,i*22.5)
            k:box(x*2.377,0.212,z*2.377, 0.063,0.074,0.035,gold,i*22.5)
        end
    end
end

-- Sweep the sail from the boom to the masthead. The lee side catches the deeper patina.
local function sail(k, side, height, spread)
    local x, y = 0.072*side, 2.817
    local panels = k.detail == 0 and 8 or 4
    local u, v, w = x, y, 0
    for i = 1, panels do
        local t = i/panels
        local a, b = x+t*spread, y+t*t*0.221
        local z = 0.41*math.sin(math.pi*t)
        k:tri(x,height,0, u,v,w, a,b,z,side == 1 and verdigris or bronze)
        k:tri(x,height,0, a,b,z, u,v,w,side == 1 and bronze or verdigris)
        if k.detail == 0 then
            k:rod(u,v,w, a,b,z, 0.032,gold,4)
            if i%2 == 0 then k:rod(x,height,0, a,b,z, 0.021,bronze,4) end
        end
        u, v, w = a, b, z
    end
end

local function ship(k)
    k:post(0,0.54,0, 0.695,0.278,rim,0.639,9)
    k:post(0,0.796,0, 0.368,1.31,bronze,0.152,10)
    k:post(0,1.97,0, 0.316,0.197,gold,0.461,10)
    k:box(0,2.278,0, 1.821,0.316,0.646,bronze)
    k:box(0,2.54,0, 2.6,0.217,0.741,bronze)
    k:box(0,2.661,0, 2.818,0.054,0.797,gold)
    for s = -1, 1, 2 do
        k:rod(s*0.782,2.211,0, s*1.448,2.673,0, 0.211,bronze,6)
    end
    k:post(0,2.66,0, 0.096,2.985,bronze,0.058,7)
    k:ball(0,5.697,0, 0.133,gold)
    k:tri(0,5.469,0, 0,5.079,0, 0.76,5.323,0.088,gold)
    k:tri(0,5.469,0, 0.76,5.323,0.088, 0,5.079,0,gold)
    sail(k,-1,5.341,-1.205)
    sail(k,1,4.828,1.314)
    if k.detail > 0 then return end
    for i = -3, 3 do k:rod(i*0.319,2.539,-0.38, i*0.319,2.539,0.38, 0.066,gold,6) end
end

-- The spouts at the foot of the mast stay with the ship, the water runs on its own.
local function spouts(k)
    for i = 0, 3 do k:at(0,0,0,i*90):rod(0,spout,0, reach,spout,0, 0.098,gold,7) end
end

function Fountain.draw(k)
    basin(k)
    ship(k)
    if k.detail == 0 then spouts(k) end
end

-- Four jets arch from the spouts into the pool.
function Fountain.water(x, z)
    local w = Water.new(x,z)
    for i = 0, 3 do
        local s, c = math.sin(i*math.pi/2), math.cos(i*math.pi/2)
        local u, v = w:jet(reach*s,spout,reach*c, 2.32*s,0.98,2.32*c, pool,{count = 260, width = 0.013, spread = 0.02, cover = 0.9})
        w:splash(u,pool,v,1.1,0.55)
    end
    return w:finish()
end

return Fountain
