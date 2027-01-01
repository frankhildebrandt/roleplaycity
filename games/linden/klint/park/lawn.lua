local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Lawn = {}
local sin, abs = math.sin, math.abs
local earth, fringe = M.gravel+0x7d6c52, M.soil+0x5d5a3a
local wool, stripe, wicker = M.wear+0x9a3f36, M.wear+0xd9cdb0, M.planks+0xa47a45
-- People cut across the lawn from the trail to the avenue. Points of the trodden line in the frame of the park.
local route = {-48,93.5, -41,86.5, -32,77, -23,69.5, -14,63.8, -5.6,60.2}
local picnic = {x = -25, z = 58}

-- A mown lawn west of the mall opens up a long view towards the skyline. Tall grass and flowers frame it.
function Lawn.biome(x, z)
    local d = ((x+32)/21)^2 + ((z-64)/32)^2
    if d < 0.62 then return "garden" end
    return d < 1 and "meadow" or "forest"
end

local function distance(x, z, a, b, u, v)
    local dx, dz = u-a, v-b
    local t = math.max(0,math.min(1,((x-a)*dx+(z-b)*dz)/(dx*dx+dz*dz)))
    return math.sqrt((x-a-t*dx)^2+(z-b-t*dz)^2)
end

-- Nothing grows on the trodden line or through the blanket.
function Lawn.clear(x, z, r)
    if abs(x-picnic.x) < r+1.1 and abs(z-picnic.z) < r+0.9 then return false end
    for i = 1, #route-3, 2 do
        if distance(x,z,route[i],route[i+1],route[i+2],route[i+3]) < r+0.45 then return false end
    end
    return true
end

-- The line widens and narrows with every step and ends in points of worn turf.
local function trodden(k, cx, cz)
    local steps = k.detail < 2 and 8 or 3
    local function edge(i, t, width)
        local x, z = route[i]+(route[i+2]-route[i])*t, route[i+1]+(route[i+3]-route[i+1])*t
        local dx, dz = route[i+2]-route[i], route[i+3]-route[i+1]
        local l, sway = math.sqrt(dx*dx+dz*dz), 0.24*sin(x*1.7+z)
        local w = width+0.13*sin(x*3.1-z*1.9)
        return x-dz/l*(sway-w), z+dx/l*(sway-w), x-dz/l*(sway+w), z+dx/l*(sway+w)
    end
    for i = 1, #route-3, 2 do
        for n = 1, steps do
            for layer, color in ipairs({fringe,earth}) do
                local y, width = 0.004+0.003*layer, layer == 1 and 0.62 or 0.36
                local a, b, c, d = edge(i,(n-1)/steps,width)
                local e, f, g, h = edge(i,n/steps,width)
                if abs((a+g)/2-cx) <= 24 and abs((b+h)/2-cz) <= 24 then
                    k:tri(a,y,b, c,y,d, g,y,h, color)
                    k:tri(a,y,b, g,y,h, e,y,f, color)
                end
            end
        end
    end
end

-- Somebody left a blanket, a basket and a ball behind for a moment.
local function rest(k)
    k:box(0,0.005,0, 1.9,0.02,1.5,wool)
    for i = -2, 2 do Paint.sheet(k,i*0.38,0.018,0,0.07,1.5,stripe) end
    for i = -1, 1 do Paint.sheet(k,0,0.02,i*0.5,1.9,0.05,stripe) end
    local basket = k:at(0.5,0.015,-0.3,24)
    basket:box(0,0.12,0, 0.44,0.24,0.3,wicker)
    basket:box(0,0.25,0, 0.47,0.03,0.33,wicker-0x1c170f)
    if k.detail > 0 then return end
    basket:loop(0,0.27,0, 0.17,0.19,0.014,wicker,true,12)
    k:post(-0.35,0.015,0.2, 0.036,0.2,M.glass+0x3d5a3c,0.036,8)
    k:post(-0.35,0.215,0.2, 0.013,0.08,M.glass+0x3d5a3c,0.013,6)
    k:post(-0.12,0.015,0.34, 0.036,0.09,0xe9e3d4,0.042,8)
    k:ball(1.6,0.12,0.9,0.11,0xe8e2d2)
end

function Lawn.draw(k, cx, cz)
    trodden(k,cx,cz)
    if k.detail < 2 and cx == -24 and cz == 72 then rest(k:at(picnic.x,0,picnic.z,17)) end
end

return Lawn
